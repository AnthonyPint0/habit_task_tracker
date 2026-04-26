import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../services/notification_service.dart';
import '../storage/hive_service.dart';

part 'app_providers.g.dart';

@Riverpod(keepAlive: true)
Future<void> appInit(Ref ref) async {
  await HiveService.init();
  await NotificationService.instance.init();
}

@Riverpod(keepAlive: true)
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  ThemeMode build() {
    final box = Hive.box<dynamic>(HiveService.settingsBox);
    final value =
        box.get('theme_mode', defaultValue: ThemeMode.system.index) as int;
    return ThemeMode.values[value];
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final box = Hive.box<dynamic>(HiveService.settingsBox);
    await box.put('theme_mode', mode.index);
  }
}

@Riverpod(keepAlive: true)
class OnboardingState extends _$OnboardingState {
  @override
  bool build() {
    final box = Hive.box<dynamic>(HiveService.settingsBox);
    return box.get('onboarding_done', defaultValue: false) as bool;
  }

  Future<void> complete() async {
    state = true;
    final box = Hive.box<dynamic>(HiveService.settingsBox);
    await box.put('onboarding_done', true);
  }
}
