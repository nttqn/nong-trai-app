// Kèm cặp (1.19.0): a new player (below cấp 20) asks a friend from cấp 40
// to be their sư phụ; once accepted, both get gifts when the đệ tử reaches
// cấp 10, 20 and 30 (only the milestones still ahead when they paired).
// The messages ride on the friends mail as kind 'friend' with item
// 'thay:...' (no rules change; older games ignore it):
//   thay:xin     đệ tử → sư phụ   asks
//   thay:nhan    sư phụ → đệ tử   accepts
//   thay:bo      either way        ends it
//   thay:moc:N   đệ tử → sư phụ   reached cấp N
// A part of farm.dart.

part of 'farm.dart';

/// A đệ tử as the sư phụ sees them: [ok] once accepted, [paid] milestones
/// the sư phụ was rewarded for.
class Disciple {
  final String uid;
  String name, av;
  int level, since;
  bool ok;
  final Set<int> paid;
  Disciple(this.uid, this.name, {this.av = '', this.level = 1, this.since = 0, this.ok = false, Set<int>? paid})
      : paid = paid ?? {};

  bool get graduated => paid.contains(FarmMentor.milestones.last);

  Map<String, dynamic> toJson() =>
      {'n': name, 'a': av, 'l': level, 's': since, if (ok) 'o': 1, if (paid.isNotEmpty) 'p': paid.toList()};
  static Disciple? fromJson(String uid, Object? o) {
    if (o is! Map || o['n'] is! String) return null;
    return Disciple(uid, o['n'] as String,
        av: o['a'] is String ? o['a'] as String : '',
        level: (o['l'] as num?)?.toInt() ?? 1,
        since: (o['s'] as num?)?.toInt() ?? 0,
        ok: o['o'] == 1,
        paid: {for (final p in (o['p'] as List? ?? const [])) if (p is num) p.toInt()});
  }
}

extension FarmMentor on Farm {
  /// A sư phụ from this level; a đệ tử below [discipleBelow] when asking.
  static const mentorLevel = 40, discipleBelow = 20;
  static const milestones = [10, 20, 30];
  /// Đệ tử being taught at once (graduated ones do not count).
  static const maxDisciples = 5;

  /// (xu, Vé Xong ngay) at each milestone, for the đệ tử and the sư phụ.
  static const discipleGift = {10: (3000, 2), 20: (8000, 3), 30: (20000, 5)};
  static const mentorGift = {10: (5000, 1), 20: (15000, 2), 30: (40000, 3)};

  // ------------------------------------------------------------ đệ tử side
  bool get hasMentor => mentorUid.isNotEmpty;
  bool get mentorAccepted => hasMentor && mentorState >= 2;

  /// Why [x] cannot be asked to be this farm's sư phụ, or null.
  String? canAskMentor(Friend x) {
    if (level >= discipleBelow) return 'Chỉ người chơi dưới cấp $discipleBelow mới xin làm đệ tử';
    if (hasMentor) return mentorAccepted ? 'Bạn đã có sư phụ rồi' : 'Bạn đang chờ $mentorName nhận lời';
    if (x.level < mentorLevel) return 'Sư phụ cần từ cấp $mentorLevel (${x.name} đang cấp ${x.level})';
    return null;
  }

  String? askMentor(Friend x) {
    final err = canAskMentor(x);
    if (err != null) return err;
    mentorUid = x.uid;
    mentorName = x.name;
    mentorState = 1;
    _ev('mentor_ask', {'level': level});
    _changed();
    return null;
  }

  /// The sư phụ accepted. A line for the inbox, or null.
  String? gotMentorAccept(String uid, String name) {
    if (mentorUid != uid || mentorState != 1) return null;
    mentorState = 2;
    mentorName = name;
    mentorFrom = level;
    _stat('mentor_got');
    _ev('mentor_paired', {'level': level});
    _changed();
    return '🎓 $name đã nhận bạn làm đệ tử! Lên cấp ${milestones.where((m) => m > level).join(', ')} cả hai cùng có quà';
  }

  /// Leaves the sư phụ (or withdraws the ask).
  void endMentor() {
    if (!hasMentor) return;
    mentorUid = mentorName = '';
    mentorState = mentorFrom = 0;
    _changed();
  }

  /// The sư phụ ended it. A line, or null.
  String? gotMentorEnd(String uid) {
    if (mentorUid != uid) return null;
    final name = mentorName;
    endMentor();
    return '🎓 $name đã thôi kèm cặp bạn';
  }

  /// The next milestone still to reach with this sư phụ, or null.
  int? get mentorNext {
    if (!mentorAccepted) return null;
    for (final m in milestones) {
      if (m > mentorFrom && !mentorPaid.contains(m)) return m;
    }
    return null;
  }

  /// Gives the đệ tử's gifts for milestones reached. Lines for the inbox.
  List<String> payMentorMilestones() {
    if (!mentorAccepted) return const [];
    final out = <String>[];
    for (final m in milestones) {
      if (m <= mentorFrom || level < m || mentorPaid.contains(m)) continue;
      final (c, t) = discipleGift[m]!;
      coins += c;
      tickets += t;
      mentorPaid.add(m);
      _stat('mentor_step');
      out.add('🎓 Đệ tử lên cấp $m: +${fmtNum(c)} xu, +$t Vé Xong ngay. $mentorName cũng có quà!');
    }
    if (out.isNotEmpty) _changed();
    return out;
  }

  /// Milestones reached but not yet told to the sư phụ.
  List<int> get mentorToSend => [for (final m in mentorPaid) if (!mentorSent.contains(m) && hasMentor) m];

  void mentorTold(int m) {
    mentorSent.add(m);
    _changed();
  }

  // ------------------------------------------------------------ sư phụ side
  bool get mentorOpen => level >= mentorLevel;
  int get activeDisciples => disciples.values.where((d) => d.ok && !d.graduated).length;
  int get discipleAsks => disciples.values.where((d) => !d.ok).length;

  /// [uid] asks this farm to teach them. A line, or null when ignored.
  String? gotDiscipleAsk(String uid, String name, String av, int level) {
    if (!mentorOpen || level >= discipleBelow) return null;
    final d = disciples[uid];
    if (d != null && d.ok) return null;
    if (d == null && disciples.length >= maxDisciples * 4) return null; // past ones pile up: keep it bounded
    disciples[uid] = Disciple(uid, name, av: av, level: level, since: _today);
    _changed();
    return '🎓 $name (cấp $level) xin làm đệ tử của bạn — mở 👥 Bạn bè để nhận';
  }

  String? canAcceptDisciple(String uid) {
    final d = disciples[uid];
    if (d == null) return 'Không còn lời xin này';
    if (d.ok) return 'Đã nhận rồi';
    if (activeDisciples >= maxDisciples) return 'Mỗi lúc kèm tối đa $maxDisciples đệ tử';
    return null;
  }

  String? acceptDisciple(String uid) {
    final err = canAcceptDisciple(uid);
    if (err != null) return err;
    disciples[uid]!.ok = true;
    _stat('mentor_take');
    _ev('mentor_accept', {'level': level});
    _changed();
    return null;
  }

  void dropDisciple(String uid) {
    if (disciples.remove(uid) != null) _changed();
  }

  /// A đệ tử ended it: they leave the list (their milestones stay paid).
  String? gotDiscipleEnd(String uid) {
    final d = disciples.remove(uid);
    if (d == null) return null;
    _changed();
    return d.ok ? '🎓 ${d.name} đã thôi làm đệ tử của bạn' : null;
  }

  /// Đệ tử [uid] reached cấp [m]. A line, or null.
  String? gotDiscipleMilestone(String uid, int m) {
    final d = disciples[uid];
    if (d == null || !d.ok || !mentorGift.containsKey(m) || d.paid.contains(m)) return null;
    final (c, t) = mentorGift[m]!;
    coins += c;
    tickets += t;
    d.paid.add(m);
    if (d.level < m) d.level = m;
    _stat('mentor_reward');
    if (m == milestones.last) _stat('mentor_grad');
    _snd('quest');
    _changed();
    return '🎓 Đệ tử ${d.name} lên cấp $m${m == milestones.last ? ' và xuất sư' : ''}: +${fmtNum(c)} xu, +$t Vé Xong ngay';
  }

  /// Disciples to show: asks first, then those being taught, then graduates.
  List<Disciple> get discipleList => disciples.values.toList()
    ..sort((a, b) {
      int rank(Disciple d) => !d.ok ? 0 : (d.graduated ? 2 : 1);
      return rank(a) != rank(b) ? rank(a).compareTo(rank(b)) : b.since.compareTo(a.since);
    });

  // ------------------------------------------------------------ save
  Map<String, dynamic>? _mentorJson() {
    if (!hasMentor && disciples.isEmpty && mentorPaid.isEmpty) return null;
    return {
      if (hasMentor) 'm': {'u': mentorUid, 'n': mentorName, 's': mentorState, 'f': mentorFrom},
      if (mentorPaid.isNotEmpty) 'p': mentorPaid.toList(),
      if (mentorSent.isNotEmpty) 't': mentorSent.toList(),
      if (disciples.isNotEmpty) 'd': {for (final d in disciples.values) d.uid: d.toJson()},
    };
  }

  void _mentorFrom(Object? j) {
    if (j is! Map) return;
    final m = j['m'];
    if (m is Map && m['u'] is String) {
      mentorUid = m['u'] as String;
      mentorName = m['n'] is String ? m['n'] as String : '';
      mentorState = (m['s'] as num?)?.toInt() ?? 1;
      mentorFrom = (m['f'] as num?)?.toInt() ?? 0;
    }
    for (final p in (j['p'] as List? ?? const [])) {
      if (p is num) mentorPaid.add(p.toInt());
    }
    for (final p in (j['t'] as List? ?? const [])) {
      if (p is num) mentorSent.add(p.toInt());
    }
    final d = j['d'];
    if (d is Map) {
      for (final e in d.entries) {
        final x = Disciple.fromJson('${e.key}', e.value);
        if (x != null) disciples[x.uid] = x;
      }
    }
  }
}
