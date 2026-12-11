// Bạn bè và Đổi công (1.18): a friend list kept in the save, a small gift
// to each friend once a day, and asking friends to chip in goods an order
// is short of (đổi công). Only the bookkeeping lives here; the messages go
// through services/friends.dart. A part of farm.dart.

part of 'farm.dart';

/// A friend, as last seen: name, avatar, level; [back] once they added this
/// farm too; [giftDay] the day a gift was last sent to them; [gave] / [got]
/// how often this farm helped them / they helped it.
class Friend {
  final String uid;
  String name, av;
  int level, since, giftDay, gave, got;
  bool back;

  /// Gia đình (1.19): what this farm calls them ([familyRoles] key, '' if
  /// not family), and what they call this farm.
  String role, theirRole;
  Friend(this.uid, this.name,
      {this.av = '', this.level = 1, this.since = 0, this.giftDay = 0, this.gave = 0, this.got = 0, this.back = false,
      this.role = '', this.theirRole = ''});

  bool get family => role.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'n': name, 'l': level, 's': since,
        if (av.isNotEmpty) 'a': av,
        if (role.isNotEmpty) 'r': role,
        if (theirRole.isNotEmpty) 'v': theirRole,
        if (giftDay != 0) 'g': giftDay,
        if (gave != 0) 'h': gave,
        if (got != 0) 'm': got,
        if (back) 'b': 1,
      };

  static Friend? fromJson(String uid, Object? o) {
    if (o is! Map) return null;
    final name = o['n'];
    if (name is! String || name.isEmpty) return null;
    int n(String k) => (o[k] as num?)?.toInt() ?? 0;
    return Friend(uid, name,
        av: o['a'] is String ? o['a'] as String : '',
        level: math.max(1, n('l')), since: n('s'), giftDay: n('g'), gave: n('h'), got: n('m'), back: n('b') == 1,
        role: familyRoles.containsKey(o['r']) ? o['r'] as String : '',
        theirRole: familyRoles.containsKey(o['v']) ? o['v'] as String : '');
  }
}

/// Gia đình (1.19, from a player's review): roles a friend can be given.
const familyRoles = {
  'ong': 'Ông', 'ba': 'Bà', 'cha': 'Ba', 'me': 'Mẹ', 'chu': 'Chú', 'co': 'Cô', 'anh': 'Anh', 'chi': 'Chị', 'em': 'Em',
};

/// Someone who added this farm and is not on its list yet.
class FriendInvite {
  final String uid, name, av;
  final int level;
  const FriendInvite(this.uid, this.name, this.av, this.level);
  Map<String, dynamic> toJson() => {'u': uid, 'n': name, 'a': av, 'l': level};
  static FriendInvite? fromJson(Object? o) {
    if (o is! Map || o['u'] is! String || o['n'] is! String) return null;
    return FriendInvite(o['u'] as String, o['n'] as String, o['a'] is String ? o['a'] as String : '', (o['l'] as num?)?.toInt() ?? 1);
  }
}

/// This farm's đổi công: [qty] of [item] wanted, [got] so far; [created]
/// (ms) names it in friends' messages.
class FriendAsk {
  final String item;
  final int qty, created;
  int got;
  FriendAsk(this.item, this.qty, this.created, {this.got = 0});
  bool get full => got >= qty;
  Map<String, dynamic> toJson() => {'i': item, 'q': qty, 'c': created, 'g': got};
  static FriendAsk? fromJson(Object? o) {
    if (o is! Map || o['i'] is! String || !items.containsKey(o['i'])) return null;
    return FriendAsk(o['i'] as String, (o['q'] as num).toInt(), (o['c'] as num).toInt(), got: (o['g'] as num?)?.toInt() ?? 0);
  }
}

/// A friend's đổi công as read from the server.
class OpenAsk {
  final String uid, name, item;
  final int qty, got, created;
  const OpenAsk(this.uid, this.name, this.item, this.qty, this.got, this.created);
  int get left => math.max(0, qty - got);
}

/// What a friend's gift turned out to be.
enum GiftKind { coins, xp, ticket }

extension FarmFriends on Farm {
  static const openLevel = 5, maxFriends = 30, maxInvites = 20;
  /// Gifts taken in a day, helps given in a day, most goods per help.
  static const giftsPerDay = 20, helpsPerDay = 5, helpMax = 10;
  /// The most one đổi công asks for, and how long it stays open.
  static const askMax = 30, askHours = 24;
  /// Coins for helping: the goods' price times this.
  static const helpPay = 1.3;
  /// Gia đình: how many, and the bonus on gifts from them / help to them.
  static const maxFamily = 8;
  static const familyGift = .5, familyHelp = .2;

  bool get friendsOpen => level >= openLevel;

  // ---------------------------------------------------------------- list
  bool isFriend(String uid) => friends.containsKey(uid);

  String? canAddFriend(String uid) {
    if (!friendsOpen) return 'Cần đạt cấp $openLevel';
    if (isFriend(uid)) return 'Đã là bạn bè';
    if (friends.length >= maxFriends) return 'Tối đa $maxFriends bạn — bỏ bớt một người trước';
    return null;
  }

  String? addFriend(String uid, String name, {String av = '', int level = 1}) {
    final err = canAddFriend(uid);
    if (err != null) return err;
    final inv = friendInvites.where((i) => i.uid == uid).firstOrNull;
    friends[uid] = Friend(uid, name, av: av, level: level, since: _today, back: inv != null);
    friendInvites.removeWhere((i) => i.uid == uid);
    _stat('friend_add');
    _ev('friend_add', {'level': level});
    _snd('quest');
    _changed();
    return null;
  }

  void removeFriend(String uid) {
    if (friends.remove(uid) != null) _changed();
  }

  void dropInvite(String uid) {
    friendInvites.removeWhere((i) => i.uid == uid);
    _changed();
  }

  /// [uid] added this farm. False when nothing changed.
  bool gotInvite(String uid, String name, String av, int level) {
    final f = friends[uid];
    if (f != null) {
      if (f.back) return false;
      f.back = true;
      _changed();
      return true;
    }
    if (friendInvites.any((i) => i.uid == uid)) return false;
    friendInvites.add(FriendInvite(uid, name, av, level));
    while (friendInvites.length > maxInvites) {
      friendInvites.removeAt(0);
    }
    _changed();
    return true;
  }

  /// Fresh name, avatar and level from the boards.
  void updateFriend(String uid, {String? name, String? av, int? level}) {
    final f = friends[uid];
    if (f == null) return;
    if (name != null && name.isNotEmpty) f.name = name;
    if (av != null) f.av = av;
    if (level != null && level > 0) f.level = level;
  }

  /// Friends: family first, then those who added back, then by level.
  List<Friend> get friendList => friends.values.toList()
    ..sort((a, b) => a.family != b.family
        ? (a.family ? -1 : 1)
        : (a.back != b.back ? (a.back ? -1 : 1) : b.level.compareTo(a.level)));

  // ---------------------------------------------------------------- gia đình
  int get familyCount => friends.values.where((f) => f.family).length;

  /// Calls friend [uid] [role] ('' to take them out of the family).
  String? setRole(String uid, String role) {
    final f = friends[uid];
    if (f == null) return 'Chưa là bạn bè';
    if (role.isNotEmpty && !familyRoles.containsKey(role)) return 'Không có vai này';
    if (role.isNotEmpty && !f.family && familyCount >= maxFamily) return 'Gia đình tối đa $maxFamily người';
    f.role = role;
    if (role.isNotEmpty) _stat('family_set');
    _ev('family_role', {'role': role.isEmpty ? 'none' : role});
    _changed();
    return null;
  }

  /// Friend [uid] calls this farm [role]. Its text, or null if nothing new.
  String? gotRole(String uid, String name, String role) {
    final f = friends[uid];
    if (f == null || (role.isNotEmpty && !familyRoles.containsKey(role)) || f.theirRole == role) return null;
    f.theirRole = role;
    _changed();
    return role.isEmpty ? null : '👨‍👩‍👧 $name nhận bạn làm ${familyRoles[role]} trong gia đình';
  }

  // ---------------------------------------------------------------- gifts
  bool giftSent(String uid) => friends[uid]?.giftDay == _today;
  int get giftsToSend => friends.values.where((f) => f.giftDay != _today).length;

  String? canGiftFriend(String uid) {
    if (!isFriend(uid)) return 'Chưa là bạn bè';
    if (giftSent(uid)) return 'Hôm nay đã tặng quà người này';
    return null;
  }

  /// After the gift was sent: a little xp for the kindness.
  void giftDone(String uid) {
    final f = friends[uid];
    if (f == null) return;
    f.giftDay = _today;
    _stat('friend_gift');
    addXp(5);
    _changed();
  }

  /// What a gift from [uid] sent on [day] holds: the same on every device,
  /// so the sender cannot choose it.
  (GiftKind, int) giftOf(String uid, int day) {
    final r = math.Random(uid.codeUnits.fold<int>(day, (a, c) => (a * 31 + c) & 0x3fffffff)).nextDouble();
    if (r < .1) return (GiftKind.ticket, 1);
    if (r < .4) return (GiftKind.xp, 20 + 2 * level);
    return (GiftKind.coins, 150 + 15 * level);
  }

  /// A gift from [uid] for [day]: taken when it is from today or yesterday,
  /// not taken before, and the day's limit is not reached. Its text, or null.
  String? receiveGift(String uid, String name, int day) {
    final today = _today;
    final yesterday = Farm.dayKey(now() - 86400000);
    if (day != today && day != yesterday) return null;
    if (giftDayKey != today) {
      giftDayKey = today;
      giftsToday = 0;
      giftSeen.removeWhere((k) => !k.endsWith('|$today') && !k.endsWith('|$yesterday'));
    }
    if (!giftSeen.add('$uid|$day')) return null;
    if (giftsToday >= giftsPerDay) return null;
    giftsToday++;
    var (kind, n) = giftOf(uid, day);
    if (kind != GiftKind.ticket && friends[uid]?.family == true) n = (n * (1 + familyGift)).round();
    final String what;
    switch (kind) {
      case GiftKind.ticket:
        tickets += n;
        what = '$n vé Xong ngay';
      case GiftKind.xp:
        addXp(n);
        what = '$n kinh nghiệm';
      case GiftKind.coins:
        coins += n;
        what = '${fmtNum(n)} xu';
    }
    _stat('friend_gift_got');
    _changed();
    return '🎁 $name tặng quà: $what';
  }

  // ---------------------------------------------------------------- đổi công
  /// What the open orders are short of, most needed first.
  Map<String, int> get shortages {
    final need = <String, int>{};
    for (final o in [...orders, ...daily]) {
      if (o.waitUntil != 0) continue;
      o.need.forEach((k, v) => need[k] = (need[k] ?? 0) + v);
    }
    final short = <String, int>{
      for (final e in need.entries)
        if (e.value > countOf(e.key)) e.key: e.value - countOf(e.key),
    };
    return Map.fromEntries(short.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
  }

  bool get askOpen => friendAsk != null && now() < friendAsk!.created + askHours * 3600000;
  int get askLeftMs => friendAsk == null ? 0 : math.max(0, friendAsk!.created + askHours * 3600000 - now());

  String? canAsk(String id, int qty) {
    if (!friendsOpen) return 'Cần đạt cấp $openLevel';
    if (friendAsk != null && askOpen && !friendAsk!.full) return 'Đang có một lời nhờ, chờ xong hoặc hủy trước';
    if (!items.containsKey(id)) return 'Không có món này';
    if (qty < 1 || qty > askMax) return 'Nhờ từ 1 đến $askMax';
    return null;
  }

  /// Opens a đổi công for [qty] of [item] (the service puts it online).
  String? postAsk(String id, int qty) {
    final err = canAsk(id, qty);
    if (err != null) return err;
    friendAsk = FriendAsk(id, qty, now());
    _stat('friend_ask');
    _ev('friend_ask', {'item': id, 'qty': qty});
    _changed();
    return null;
  }

  void closeAsk() {
    if (friendAsk == null) return;
    friendAsk = null;
    _changed();
  }

  /// A friend's goods arrived: they are this farm's whatever the ask (the
  /// helper has given them up); they count towards [friendAsk] when they
  /// are for it. Its text.
  String receiveHelp(String uid, String name, String id, int qty, int askId) {
    if (!items.containsKey(id) || qty < 1) return '';
    qty = math.min(qty, helpMax);
    inv[id] = countOf(id) + qty;
    final a = friendAsk;
    if (a != null && a.created == askId && a.item == id) a.got += qty;
    friends[uid]?.got++;
    _stat('friend_helped');
    _changed();
    return '🤝 $name góp $qty ${item(id).name.toLowerCase()} cho bạn';
  }

  int get helpsLeft => helpDayKey == _today ? math.max(0, helpsPerDay - helpsToday) : helpsPerDay;

  /// Coins and xp for giving [n] of [item] (to friend [uid]: more for family).
  (int, int) helpPayOf(String id, int n, [String? uid]) =>
      ((item(id).price * n * (helpPay + (friends[uid]?.family == true ? familyHelp : 0))).round(), 3 * n + level);

  String? canHelp(String uid, OpenAsk a, int n) {
    if (!isFriend(uid)) return 'Chưa là bạn bè';
    if (helpsLeft <= 0) return 'Hôm nay đã góp đủ $helpsPerDay lần';
    if (n < 1 || n > helpMax) return 'Góp từ 1 đến $helpMax';
    if (n > a.left) return 'Bạn ấy chỉ còn thiếu ${a.left}';
    if (countOf(a.item) < n) return 'Không đủ ${item(a.item).name.toLowerCase()}';
    return null;
  }

  /// After the goods were sent: they leave the barn, the pay comes in.
  String? helpDone(String uid, OpenAsk a, int n) {
    final err = canHelp(uid, a, n);
    if (err != null) return err;
    _spend({a.item: n});
    final (c, x) = helpPayOf(a.item, n, uid);
    coins += c;
    addXp(x);
    if (helpDayKey != _today) {
      helpDayKey = _today;
      helpsToday = 0;
    }
    helpsToday++;
    friends[uid]!.gave++;
    _stat('friend_help');
    _ev('friend_help', {'item': a.item, 'qty': n});
    _snd('coin');
    _changed();
    return null;
  }

  /// For the Thêm grid: invites waiting, and a đổi công that is full.
  int get friendsBadge => friendsOpen ? friendInvites.length + (friendAsk?.full == true ? 1 : 0) + discipleAsks : 0;

  // ---------------------------------------------------------------- save
  Map<String, dynamic>? _friendsJson() {
    if (friends.isEmpty && friendInvites.isEmpty && friendAsk == null && giftSeen.isEmpty && helpsToday == 0) return null;
    return {
      'l': {for (final f in friends.values) f.uid: f.toJson()},
      if (friendInvites.isNotEmpty) 'i': [for (final i in friendInvites) i.toJson()],
      if (friendAsk != null) 'a': friendAsk!.toJson(),
      if (giftSeen.isNotEmpty) 'gs': giftSeen.toList(),
      'gd': giftDayKey, 'gn': giftsToday, 'hd': helpDayKey, 'hn': helpsToday,
    };
  }

  void _friendsLoad(Object? raw) {
    if (raw is! Map) return;
    final l = raw['l'];
    if (l is Map) {
      for (final e in l.entries) {
        final f = Friend.fromJson('${e.key}', e.value);
        if (f != null && friends.length < maxFriends) friends[f.uid] = f;
      }
    }
    for (final i in (raw['i'] as List? ?? const [])) {
      final v = FriendInvite.fromJson(i);
      if (v != null) friendInvites.add(v);
    }
    friendAsk = FriendAsk.fromJson(raw['a']);
    giftSeen.addAll([for (final x in (raw['gs'] as List? ?? const [])) '$x']);
    giftDayKey = (raw['gd'] as num?)?.toInt() ?? 0;
    giftsToday = (raw['gn'] as num?)?.toInt() ?? 0;
    helpDayKey = (raw['hd'] as num?)?.toInt() ?? 0;
    helpsToday = (raw['hn'] as num?)?.toInt() ?? 0;
  }
}
