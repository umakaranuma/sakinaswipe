// Records what RevenueCat reports about a subscription in the `subscriptions`
// table. The app never reads entitlement from here; it is for you to manage and
// look up. Setup: docs/ACCOUNTS.md, "Subscription records".

import { createClient } from "npm:@supabase/supabase-js@2";

const ENTITLEMENT = "sakina_swipe_pro";
const USER_ID =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

interface RevenueCatEvent {
  type: string;
  app_user_id?: string;
  original_app_user_id?: string;
  aliases?: string[];
  entitlement_ids?: string[] | null;
  product_id?: string;
  store?: string;
  environment?: string;
  expiration_at_ms?: number | null;
  event_timestamp_ms: number;
  transferred_from?: string[];
}

const supabase = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

Deno.serve(async (request) => {
  const secret = Deno.env.get("REVENUECAT_WEBHOOK_SECRET");
  if (!secret || request.headers.get("Authorization") !== secret) {
    return new Response("Unauthorized", { status: 401 });
  }

  const { event } = (await request.json()) as { event: RevenueCatEvent };

  // Moved to another account: the old one no longer has it. The new owner's
  // row arrives with their next event.
  if (event.type === "TRANSFER") {
    const from = (event.transferred_from ?? []).filter((id) => USER_ID.test(id));
    if (from.length > 0) {
      const { error } = await supabase
        .from("subscriptions")
        .update({
          is_active: false,
          will_renew: false,
          last_event: event.type,
          last_event_at: new Date(event.event_timestamp_ms).toISOString(),
        })
        .in("user_id", from);
      if (error) return new Response(error.message, { status: 500 });
    }
    return new Response("ok");
  }

  // A customer first seen signed out is known by an anonymous ID too, and the
  // account's ID may then be only one of the aliases.
  const userId = [
    event.app_user_id,
    event.original_app_user_id,
    ...(event.aliases ?? []),
  ].find((id) => id && USER_ID.test(id));
  if (!userId || !event.entitlement_ids?.includes(ENTITLEMENT)) {
    return new Response("ignored");
  }

  // Events can arrive late; never overwrite news with something older.
  const happenedAt = new Date(event.event_timestamp_ms);
  const { data: current } = await supabase
    .from("subscriptions")
    .select("last_event_at")
    .eq("user_id", userId)
    .maybeSingle();
  if (current && new Date(current.last_event_at) > happenedAt) {
    return new Response("stale");
  }

  const expiresAt = event.expiration_at_ms
    ? new Date(event.expiration_at_ms)
    : null;
  const hasEnded = event.type === "EXPIRATION";

  const { error } = await supabase.from("subscriptions").upsert({
    user_id: userId,
    is_active: !hasEnded && (expiresAt === null || expiresAt > new Date()),
    // A one-off purchase, which includes access granted by hand, never renews.
    will_renew: !hasEnded &&
      !["CANCELLATION", "NON_RENEWING_PURCHASE"].includes(event.type),
    product_id: event.product_id ?? null,
    store: event.store ?? null,
    environment: event.environment ?? null,
    expires_at: expiresAt?.toISOString() ?? null,
    last_event: event.type,
    last_event_at: happenedAt.toISOString(),
  });
  // A failure makes RevenueCat try again later. The commonest cause is a user
  // that has since been deleted (foreign key), which retrying will not fix.
  if (error && error.code !== "23503") {
    return new Response(error.message, { status: 500 });
  }
  return new Response("ok");
});
