// Bạn bè và Đổi công (1.18) over Firestore. Messages to a player go to
// `mail/{to}/items/{from_kind_...}`: create-only by the sender, read and
// deleted by the owner, who applies them on the next pull (like visits).
// Each player's open đổi công is `asks/{uid}`, read by anyone signed in.
// The farm keeps the list and the bookkeeping (core/farm_friends.dart).

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/avatars.dart';
import '../core/farm.dart';
import 'analytics.dart';
import 'leaderboard.dart';
import 'neighbors.dart';

class Friends extends ChangeNotifier {
  Friends._();
  static final Friends instance = Friends._();

  static const _t = Duration(seconds: 12);

  Neighbors get _nb => Neighbors.instance;
  bool get available => _nb.available;
  String? get myUid => _nb.myUid;

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> _mail(String to) => _db.collection('mail').doc(to).collection('items');
  CollectionReference<Map<String, dynamic>> get _asks => _db.collection('asks');

  /// Friends' open đổi công, by uid, as last read (not saved).
  final Map<String, OpenAsk> asks = {};

  /// Dev screenshots: fake friends' asks without a server.
  void debugAsks(List<OpenAsk> l) {
    asks
      ..clear()
      ..addAll({for (final a in l) a.uid: a});
  }

  Map<String, Object?> _from(Farm f, String kind) => {
        'from': myUid,
        'name': f.name.trim().isEmpty ? 'Hàng xóm' : f.name.trim(),
        'av': f.avatarTag,
        'level': f.level,
        'kind': kind,
        'at': FieldValue.serverTimestamp(),
      };

  // ------------------------------------------------------------ list
  /// Adds [uid] here and tells them (they may add back).
  Future<String?> add(Farm f, String uid, String name, {String av = '', int level = 1}) async {
    final me = myUid;
    if (!available || me == null) return 'Đăng nhập để kết bạn';
    if (uid == me) return 'Đây là nông trại của bạn';
    final err = f.addFriend(uid, name, av: av, level: level);
    if (err != null) return err;
    Analytics.instance.log('friend_add');
    try {
      await _mail(uid).doc('${me}_friend_${DateTime.now().millisecondsSinceEpoch}').set(_from(f, 'friend')).timeout(_t);
    } catch (e) {
      debugPrint('friend invite failed: $e');
    }
    return null;
  }

  /// Names, avatars and levels from the level board, and friends' open
  /// đổi công. Called when the friends sheet opens.
  Future<void> refresh(Farm f) async {
    if (!available || f.friends.isEmpty) return;
    final ids = f.friends.keys.toList();
    final fresh = <String, OpenAsk>{};
    try {
      for (var i = 0; i < ids.length; i += 30) {
        final part = ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30);
        final rows = await _db.collection('leaderboard').where(FieldPath.documentId, whereIn: part).get().timeout(_t);
        for (final d in rows.docs) {
          final e = LbEntry.fromDoc(d.id, d.data());
          if (e != null) f.updateFriend(d.id, name: e.name, av: e.av, level: e.level);
        }
        final open = await _asks.where(FieldPath.documentId, whereIn: part).get().timeout(_t);
        final now = DateTime.now().millisecondsSinceEpoch;
        for (final d in open.docs) {
          final a = askOf(d.id, d.data(), now);
          if (a != null) fresh[d.id] = a;
        }
      }
      asks
        ..clear()
        ..addAll(fresh);
      notifyListeners();
    } catch (e) {
      debugPrint('friends refresh failed: $e');
    }
  }

  /// A friend's đổi công from its doc, or null when it is closed, full or
  /// past its 24 hours.
  @visibleForTesting
  static OpenAsk? askOf(String uid, Map<String, dynamic> m, int nowMs) {
    final item = m['item'], qty = m['qty'], got = m['got'], created = m['created'];
    if (item is! String || qty is! num || created is! num) return null;
    final a = OpenAsk(uid, m['name'] is String ? m['name'] as String : 'Bạn bè', item, qty.toInt(),
        got is num ? got.toInt() : 0, created.toInt());
    if (a.left <= 0 || nowMs > a.created + FarmFriends.askHours * 3600000) return null;
    return a;
  }

  // ------------------------------------------------------------ gifts
  Future<String?> gift(Farm f, String uid) async {
    final me = myUid;
    if (!available || me == null) return 'Đăng nhập để tặng quà';
    final err = f.canGiftFriend(uid);
    if (err != null) return err;
    final day = Farm.dayKey(f.now());
    try {
      await _mail(uid).doc('${me}_gift_$day').set({..._from(f, 'gift'), 'day': day}).timeout(_t);
    } on FirebaseException catch (e) {
      // the doc is there: sent from another device today
      if (e.code != 'permission-denied') return 'Không gửi được quà, thử lại sau';
    } catch (_) {
      return 'Không gửi được quà, thử lại sau';
    }
    f.giftDone(uid);
    Analytics.instance.log('friend_gift');
    return null;
  }

  /// Gia đình: calls friend [uid] [role] and tells them.
  Future<String?> setRole(Farm f, String uid, String role) async {
    final me = myUid;
    if (!available || me == null) return 'Đăng nhập để chọn vai';
    final err = f.setRole(uid, role);
    if (err != null) return err;
    try {
      await _mail(uid)
          .doc('${me}_friend_${DateTime.now().millisecondsSinceEpoch}')
          .set({..._from(f, 'friend'), 'item': 'vai:$role'}).timeout(_t);
    } catch (e) {
      debugPrint('family role failed: $e');
    }
    return null;
  }

  // ------------------------------------------------------------ kèm cặp
  /// A kèm cặp message to [uid] (core/farm_mentor.dart): kind 'friend'
  /// with item 'thay:...', which the rules already allow.
  Future<bool> _thay(Farm f, String uid, String what) async {
    final me = myUid;
    if (!available || me == null) return false;
    try {
      await _mail(uid)
          .doc('${me}_friend_${DateTime.now().millisecondsSinceEpoch}')
          .set({..._from(f, 'friend'), 'item': 'thay:$what'}).timeout(_t);
      return true;
    } catch (e) {
      debugPrint('mentor mail failed: $e');
      return false;
    }
  }

  /// Đệ tử: asks friend [x] to be their sư phụ.
  Future<String?> askMentor(Farm f, Friend x) async {
    if (!available || myUid == null) return 'Đăng nhập để xin làm đệ tử';
    final err = f.canAskMentor(x);
    if (err != null) return err;
    if (!await _thay(f, x.uid, 'xin')) return 'Không gửi được lời xin, thử lại sau';
    f.askMentor(x);
    Analytics.instance.log('mentor_ask');
    return null;
  }

  /// Đệ tử: leaves the sư phụ, or withdraws the ask.
  Future<void> endMentor(Farm f) async {
    final uid = f.mentorUid;
    if (uid.isEmpty) return;
    f.endMentor();
    await _thay(f, uid, 'bo');
  }

  /// Sư phụ: takes [uid] as đệ tử.
  Future<String?> acceptDisciple(Farm f, String uid) async {
    if (!available || myUid == null) return 'Đăng nhập để nhận đệ tử';
    final err = f.canAcceptDisciple(uid);
    if (err != null) return err;
    if (!await _thay(f, uid, 'nhan')) return 'Không gửi được, thử lại sau';
    f.acceptDisciple(uid);
    Analytics.instance.log('mentor_accept');
    return null;
  }

  /// Sư phụ: turns down an ask, or stops teaching [uid].
  Future<void> dropDisciple(Farm f, String uid) async {
    f.dropDisciple(uid);
    await _thay(f, uid, 'bo');
  }

  /// Đệ tử: gifts for milestones reached, and the sư phụ told about them.
  Future<List<String>> mentorRound(Farm f) async {
    final lines = f.payMentorMilestones();
    for (final m in f.mentorToSend) {
      if (await _thay(f, f.mentorUid, 'moc:$m')) f.mentorTold(m);
    }
    return lines;
  }

  /// A 'thay:...' message from [from]. Its line, or null.
  @visibleForTesting
  static String? mentorMail(Farm f, String from, String name, String av, int level, String what) {
    if (what == 'xin') return f.gotDiscipleAsk(from, name, av, level);
    if (what == 'nhan') return f.gotMentorAccept(from, name);
    if (what == 'bo') return f.gotMentorEnd(from) ?? f.gotDiscipleEnd(from);
    if (what.startsWith('moc:')) {
      final m = int.tryParse(what.substring(4));
      if (m == null) return null;
      f.disciples[from]?.level = level;
      return f.gotDiscipleMilestone(from, m);
    }
    return null;
  }

  // ------------------------------------------------------------ đổi công
  Future<String?> postAsk(Farm f, String item, int qty) async {
    final me = myUid;
    if (!available || me == null) return 'Đăng nhập để nhờ bạn bè';
    final err = f.postAsk(item, qty);
    if (err != null) return err;
    final ok = await _putAsk(f);
    if (!ok) {
      f.closeAsk();
      return 'Không gửi được lời nhờ, thử lại sau';
    }
    return null;
  }

  Future<bool> _putAsk(Farm f) async {
    final me = myUid, a = f.friendAsk;
    if (me == null || a == null) return false;
    try {
      await _asks.doc(me).set({
        'name': f.name.trim().isEmpty ? 'Hàng xóm' : f.name.trim(),
        'av': f.avatarTag,
        'level': f.level,
        'item': a.item,
        'qty': a.qty,
        'got': a.got > a.qty ? a.qty : a.got,
        'created': a.created,
        'updated': FieldValue.serverTimestamp(),
      }).timeout(_t);
      return true;
    } catch (e) {
      debugPrint('ask put failed: $e');
      return false;
    }
  }

  Future<void> closeAsk(Farm f) async {
    f.closeAsk();
    final me = myUid;
    if (!available || me == null) return;
    try {
      await _asks.doc(me).delete().timeout(_t);
    } catch (_) {}
  }

  /// Gives [n] of [a]'s item to friend [a.uid].
  Future<String?> help(Farm f, OpenAsk a, int n) async {
    final me = myUid;
    if (!available || me == null) return 'Đăng nhập để góp hàng';
    final err = f.canHelp(a.uid, a, n);
    if (err != null) return err;
    try {
      await _mail(a.uid).doc('${me}_help_${a.created}').set({
        ..._from(f, 'help'),
        'item': a.item,
        'qty': n,
        'ask': a.created,
      }).timeout(_t);
    } on FirebaseException catch (e) {
      return e.code == 'permission-denied'
          ? 'Bạn đã góp cho lời nhờ này rồi, hoặc lời nhờ đã đóng'
          : 'Không gửi được hàng, thử lại sau';
    } catch (_) {
      return 'Không gửi được hàng, thử lại sau';
    }
    final done = f.helpDone(a.uid, a, n);
    if (done == null) {
      asks[a.uid] = OpenAsk(a.uid, a.name, a.item, a.qty, a.got + n, a.created);
      Analytics.instance.log('friend_help', {'item': a.item, 'qty': n});
      notifyListeners();
    }
    return done;
  }

  // ------------------------------------------------------------ inbox
  /// Owner side: invites, gifts and goods from friends; their lines go to
  /// the neighbours' inbox (the farm screen shows them).
  Future<void> pull(Farm f) async {
    final me = myUid;
    if (!available || me == null) return;
    final lines = <String>[];
    final hadAsk = f.friendAsk?.got;
    try {
      final snap = await _mail(me).limit(100).get().timeout(_t);
      for (final d in snap.docs) {
        final m = d.data();
        final from = m['from'], name = m['name'];
        if (from is String && name is String && d.id.startsWith('${from}_')) {
          final av = avatarOf(m['av']);
          final level = (m['level'] as num?)?.toInt() ?? 1;
          switch (m['kind']) {
            case 'friend':
              final it = m['item'];
              // 1.19.0: kèm cặp rides in 'item' ('thay:xin'); not a friend invite
              if (it is String && it.startsWith('thay:')) {
                final line = mentorMail(f, from, name, av, level, it.substring(5));
                if (line != null) lines.add(line);
                f.updateFriend(from, level: level);
                break;
              }
              if (f.gotInvite(from, name, av, level) && !f.isFriend(from)) lines.add('👋 $name đã kết bạn với bạn');
              // 1.19: a family role rides in 'item' ('vai:cha'); older games ignore it
              if (it is String && it.startsWith('vai:')) {
                final line = f.gotRole(from, name, it.substring(4));
                if (line != null) lines.add(line);
              }
            case 'gift':
              final line = f.receiveGift(from, name, (m['day'] as num?)?.toInt() ?? 0);
              if (line != null) lines.add(line);
            case 'help':
              final line = f.receiveHelp(from, name, '${m['item']}', (m['qty'] as num?)?.toInt() ?? 0,
                  (m['ask'] as num?)?.toInt() ?? 0);
              if (line.isNotEmpty) lines.add(line);
          }
        }
        unawaited(d.reference.delete().catchError((_) {}));
      }
    } catch (e) {
      debugPrint('friend mail failed: $e');
    }
    lines.addAll(await mentorRound(f));
    final a = f.friendAsk;
    if (a != null && a.got != hadAsk) {
      if (a.full) lines.add('✅ Bạn bè đã góp đủ ${a.qty} cho lời nhờ đổi công');
      unawaited(a.full ? _asks.doc(me).delete().then((_) {}, onError: (_) {}) : _putAsk(f));
    } else if (a != null && !f.askOpen) {
      unawaited(closeAsk(f));
    }
    _nb.addInbox(lines);
  }

  /// The account is going away: its đổi công and mail too.
  Future<void> withdraw() async {
    final me = myUid;
    if (me == null) return;
    try {
      await _asks.doc(me).delete();
      final m = await _mail(me).get();
      for (final d in m.docs) {
        await d.reference.delete();
      }
    } catch (_) {}
  }
}
