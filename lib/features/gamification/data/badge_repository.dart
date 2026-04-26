import 'package:hive/hive.dart';

import '../../../core/storage/hive_service.dart';
import '../domain/app_badge.dart';

class BadgeRepository {
  BadgeRepository(this._box);

  final Box<AppBadge> _box;

  List<AppBadge> allBadges() =>
      _box.values.toList()
        ..sort((a, b) => b.unlockedAt.compareTo(a.unlockedAt));

  Future<void> addBadge(AppBadge badge) async {
    await _box.put(badge.id, badge);
  }
}

BadgeRepository createBadgeRepository() {
  return BadgeRepository(Hive.box<AppBadge>(HiveService.badgesBox));
}
