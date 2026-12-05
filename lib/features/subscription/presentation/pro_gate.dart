import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/presentation/paywall_screen.dart';

/// Whether [feature] may be used, offering Sakina Pro first to those who have
/// not got it.
Future<bool> ensurePro(BuildContext context, ProFeature feature) async {
  final pro = context.read<ProController>();
  if (pro.allows(feature)) return true;

  await Navigator.of(context).push(PaywallScreen.route(highlight: feature));
  return pro.allows(feature);
}
