import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';

extension ProFeatureIcon on ProFeature {
  IconData get icon => switch (this) {
    ProFeature.themes => Icons.palette_outlined,
    ProFeature.plainImages => Icons.image_outlined,
    ProFeature.history => Icons.local_fire_department_outlined,
    ProFeature.dailyWidget => Icons.widgets_outlined,
  };
}
