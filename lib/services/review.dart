// Store rating: the system's own in-app review card (Google Play In-App
// Review, SKStoreReviewController on iOS) at a happy moment, closing the
// level-up dialog, plus a menu row that opens the store page.
//
// The stores never say whether the card showed or what was given, and both
// cap how often it may show, so asks are rare: from cấp 10, after two days
// of play on this phone, then 45 days apart, three times in all. No "do you
// like the game?" question first: Play forbids steering who gets asked.

import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics.dart';

class ReviewService {
  ReviewService._();
  static final ReviewService instance = ReviewService._();

  static const appStoreId = '6838682662';
  static const minLevel = 10, maxAsks = 3;
  static const firstWait = Duration(days: 2), between = Duration(days: 45);

  static const _kFirst = 'rv_first', _kAsks = 'rv_asks', _kLast = 'rv_last';

  final _review = InAppReview.instance;
  bool _busy = false;

  /// Whether the store card may be asked for now.
  @visibleForTesting
  static bool due({required int level, required int now, required int first, required int asks, required int last}) {
    if (level < minLevel || asks >= maxAsks) return false;
    if (now - first < firstWait.inMilliseconds) return false;
    return asks == 0 || now - last >= between.inMilliseconds;
  }

  /// Called once the game is up: starts the two-day wait on this phone.
  Future<void> init() async {
    if (kIsWeb) return;
    try {
      final p = await SharedPreferences.getInstance();
      if (!p.containsKey(_kFirst)) await p.setInt(_kFirst, DateTime.now().millisecondsSinceEpoch);
    } catch (_) {}
  }

  /// After the level-up dialog closes at [level].
  Future<void> maybeAsk(int level) async {
    if (kIsWeb || _busy) return;
    _busy = true;
    try {
      final p = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      final first = p.getInt(_kFirst);
      if (first == null) {
        await p.setInt(_kFirst, now);
        return;
      }
      final asks = p.getInt(_kAsks) ?? 0;
      if (!due(level: level, now: now, first: first, asks: asks, last: p.getInt(_kLast) ?? 0)) return;
      if (!await _review.isAvailable()) return;
      // counted before asking: the card may not show (store quota) and
      // there is no way to tell
      await p.setInt(_kAsks, asks + 1);
      await p.setInt(_kLast, now);
      Analytics.instance.log('review_ask', {'level': level, 'n': asks + 1});
      await _review.requestReview();
    } catch (e) {
      debugPrint('review ask failed: $e');
    } finally {
      _busy = false;
    }
  }

  /// The menu row: the game's store page, where the stars and the review
  /// are written.
  Future<void> openStore() async {
    Analytics.instance.log('review_open');
    try {
      await _review.openStoreListing(appStoreId: appStoreId);
    } catch (e) {
      debugPrint('store page failed: $e');
    }
  }
}
