import 'dart:math';

import 'package:flutter/material.dart';

LinearGradient generateGradient(
  String slotId, {
  Color? manualStart,
  Color? manualEnd,
}) {
  if (manualStart != null && manualEnd != null) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [manualStart, manualEnd],
    );
  }

  // Deterministic gradient generation keeps a slot color stable across app launches.
  final seed = slotId.hashCode;
  final rng = Random(seed);
  final hue1 = rng.nextDouble() * 360;
  final hue2 = (hue1 + 40 + rng.nextDouble() * 80) % 360;
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      HSLColor.fromAHSL(1, hue1, 0.7, 0.35).toColor(),
      HSLColor.fromAHSL(1, hue2, 0.65, 0.25).toColor(),
    ],
  );
}
