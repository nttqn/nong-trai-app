// Kênh Thế Giới: one public chat for every signed-in farmer (same design
// as kiem-hiep-app). The rules here are mirrored by the server's
// (database.rules.json), which is what actually enforces them.
import 'avatars.dart';

const int chatMaxLen = 120;

/// The newest this many messages are shown.
const int chatShown = 100;

/// One message per player per this long (2 minutes until 1.15).
const Duration chatCooldown = Duration(seconds: 20);

/// Older messages may be swept by any sender.
const Duration chatKeep = Duration(days: 3);

/// The message a reply answers: who wrote it and the start of what they
/// wrote (copied into the reply, so it still shows once the original is
/// swept or out of the last hundred).
class ChatReply {
  const ChatReply(this.id, this.uid, this.name, this.text);
  final String id, uid, name, text;

  /// Quoting [m]: its first [chatQuoteLen] characters.
  factory ChatReply.of(ChatMsg m) => ChatReply(m.id, m.uid, m.name, chatSnippet(m.text));

  Map<String, String> toMap() => {'id': id, 'uid': uid, 'name': name, 'text': text};

  static ChatReply? fromMap(Object? v) {
    if (v is! Map) return null;
    final id = v['id'], uid = v['uid'], name = v['name'], text = v['text'];
    if (id is! String || uid is! String || name is! String || text is! String) return null;
    return ChatReply(id, uid, chatCensor(name), chatCensor(text));
  }
}

/// How much of a message a reply quotes.
const int chatQuoteLen = 50;

/// The start of [text], at most [chatQuoteLen] UTF-16 units (never half an
/// emoji), with … when cut.
String chatSnippet(String text) {
  if (text.length <= chatQuoteLen) return text;
  var end = chatQuoteLen - 1;
  final c = text.codeUnitAt(end - 1);
  if (c >= 0xD800 && c <= 0xDBFF) end--;
  return '${text.substring(0, end).trimRight()}…';
}

class ChatMsg {
  const ChatMsg({
    required this.id,
    required this.uid,
    required this.name,
    required this.level,
    required this.text,
    required this.at,
    this.av = '',
    this.re,
  });

  /// The message this one answers (1.18), if any.
  final ChatReply? re;

  final String id;
  final String uid;

  /// The sender's farm name.
  final String name;
  final int level;
  final String text;

  /// Server time, ms since epoch.
  final int at;

  /// The sender's Ảnh đại diện id ('' = default).
  final String av;

  static ChatMsg? fromMap(String id, Object? v) {
    if (v is! Map) return null;
    try {
      return ChatMsg(
        id: id,
        uid: v['uid'] as String,
        name: chatCensor(v['name'] as String),
        level: (v['level'] as num).toInt(),
        // The sender's app filters too; filter again for old or modded ones.
        text: chatCensor(v['text'] as String),
        at: (v['at'] as num).toInt(),
        av: avatarOf(v['av']),
        re: ChatReply.fromMap(v['re']),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Chat order: by server time, then id. Not by push id alone: a push id
/// comes from the sender's phone clock, and one phone set hours ahead
/// (2026-12-07, a 16:11 message keyed as 23:10) pinned its message under
/// every newer one and hid the new-message count from everyone until then.
int chatOrder(ChatMsg a, ChatMsg b) {
  final c = a.at.compareTo(b.at);
  return c != 0 ? c : a.id.compareTo(b.id);
}

/// How long until a player who last sent at [lastAt] (server ms) may send
/// again, at server time [now]; zero when they may.
Duration chatWait(int? lastAt, int now) {
  if (lastAt == null) return Duration.zero;
  final left = lastAt + chatCooldown.inMilliseconds - now;
  return left <= 0 ? Duration.zero : Duration(milliseconds: left);
}

/// `1:05` style countdown.
String chatWaitLabel(Duration d) {
  final s = (d.inMilliseconds / 1000).ceil();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// A message as it is sent: one line, trimmed, at most [chatMaxLen]
/// characters, swear words starred. Empty when nothing is left.
String chatClean(String raw) {
  var t = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  // The server counts UTF-16 units (an emoji is two); never split one.
  if (t.length > chatMaxLen) {
    var end = chatMaxLen;
    final c = t.codeUnitAt(end - 1);
    if (c >= 0xD800 && c <= 0xDBFF) end--;
    t = t.substring(0, end).trimRight();
  }
  return chatCensor(t);
}

// Whole words only, with their accents: unaccented spellings such as
// "lon", "cac" or "buoi" are everyday words (lợn, các, buổi).
const _swears = {
  'đụ', 'địt', 'đéo', 'đếch', 'lồn', 'cặc', 'buồi', 'đĩ', 'điếm', //
  'đm', 'dm', 'đmm', 'dmm', 'đcm', 'dcm', 'đcmm', 'dcmm', 'đkm', 'dkm', 'vcl', 'vkl', 'vcc', 'vl',
  'clm', 'cmm', 'cmn', 'cc', 'loz', 'lìn', 'đjt', 'djt', 'dit', 'đit', 'cak', 'kak',
  'fuck', 'fucking', 'fck', 'shit', 'bitch', 'dick', 'pussy', 'cunt',
};

// Repeated letters are folded first, so "địttt" and "vclll" are caught.
final _word = RegExp(r'[\p{L}\p{M}\p{N}]+', unicode: true);

bool _isSwear(String w) {
  final lower = w.toLowerCase();
  if (_swears.contains(lower)) return true;
  final folded = lower.replaceAllMapped(RegExp(r'(.)\1+', unicode: true), (m) => m[1]!);
  return _swears.contains(folded);
}

/// [text] with every swear word replaced by stars.
String chatCensor(String text) =>
    text.replaceAllMapped(_word, (m) => _isSwear(m[0]!) ? '*' * m[0]!.runes.length : m[0]!);
