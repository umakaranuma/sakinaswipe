import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/daily_widget/application/daily_widget_sync.dart';
import 'package:sakina_swipe/features/daily_widget/domain/widget_entry.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/data/designed_plans.dart';
import 'package:sakina_swipe/features/subscription/data/local_test_subscription_service.dart';

import '../support/fakes.dart';
import '../support/test_dependencies.dart';

void main() {
  final entries = widgetEntries(loadBundledCatalog());

  test('the widget has enough texts, all short enough to show whole', () {
    expect(entries.length, greaterThanOrEqualTo(7));
    for (final entry in entries) {
      expect(
        entry.arabic.length,
        lessThanOrEqualTo(WidgetEntry.maxArabicLength),
      );
      expect(
        entry.translation.length,
        lessThanOrEqualTo(WidgetEntry.maxTranslationLength),
      );
      expect(entry.reference, isNotEmpty);
    }
  });

  test('the widget unlocks and locks with the membership', () async {
    final pro = ProController(
      LocalTestSubscriptionService(
        preferences: await emptyPreferences(),
        checkout: (_) async => TestCheckoutResult.paid,
      ),
      accounts: FakeAuthService(
        signedIn: FakeAuthService.defaultAccount,
      ).account,
    );
    final gateway = FakeHomeWidgetGateway();
    final sync = DailyWidgetSync(pro: pro, gateway: gateway, entries: entries);

    await sync.push();
    await pro.purchase(designedPlans.first);
    await pro.endTestSubscription();
    await pumpEventQueue();

    expect(gateway.updates.map((u) => u.isUnlocked), [false, true, false]);
    expect(gateway.updates.last.entries, entries.length);
    sync.dispose();
  });
}
