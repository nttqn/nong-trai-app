import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/chat.dart';

void main() {
  test('swear words are starred, everyday words are not', () {
    expect(chatCensor('đm thằng này'), '** thằng này');
    expect(chatCensor('Vui quá VCL!'), 'Vui quá ***!');
    expect(chatCensor('địttt'), '*****');
    // Unaccented look-alikes of swears are ordinary Vietnamese.
    expect(chatCensor('lon nuoc, cac ban, buoi sang'), 'lon nuoc, cac ban, buoi sang');
    expect(chatCensor('Ai bán lúa nếp cẩm không?'), 'Ai bán lúa nếp cẩm không?');
  });

  test('messages are one trimmed line within the limit', () {
    expect(chatClean('  chào\n\nbà   con  '), 'chào bà con');
    expect(chatClean('   '), '');
    expect(chatClean('a' * 300).length, chatMaxLen);
    // An emoji straddling the limit is dropped whole, not split.
    expect(chatClean('${'a' * (chatMaxLen - 1)}😀'), 'a' * (chatMaxLen - 1));
  });

  test('cooldown', () {
    const t = 1000000000;
    expect(chatWait(null, t), Duration.zero);
    expect(chatWait(t, t), chatCooldown);
    expect(chatWait(t, t + chatCooldown.inMilliseconds), Duration.zero);
    expect(chatWaitLabel(const Duration(minutes: 1, seconds: 32)), '1:32');
    expect(chatWaitLabel(const Duration(milliseconds: 59500)), '1:00');
  });

  test('messages read from the database', () {
    final m = ChatMsg.fromMap('k', {'uid': 'u', 'name': 'Trại vcl', 'level': 44, 'text': 'đm', 'at': 5});
    expect(m, isNotNull);
    expect(m!.text, '**');
    expect(m.name, 'Trại ***');
    expect(ChatMsg.fromMap('k', 'junk'), isNull);
    expect(ChatMsg.fromMap('k', {'uid': 'u'}), isNull);
  });

  test('a reply quotes the start of the message it answers, within the server limits', () {
    const m = ChatMsg(id: '-Nabc', uid: 'u1', name: 'Vườn Bác Tư', level: 38, text: 'Chào bà con', at: 1);
    final r = ChatReply.of(m);
    expect(r.toMap(), {'id': '-Nabc', 'uid': 'u1', 'name': 'Vườn Bác Tư', 'text': 'Chào bà con'});
    final long = chatSnippet('a' * 200);
    expect(long.length, lessThanOrEqualTo(chatQuoteLen));
    expect(long, endsWith('…'));
    // never half an emoji
    final e = chatSnippet('${'a' * (chatQuoteLen - 2)}😀😀😀');
    expect(e.codeUnits.where((c) => c >= 0xD800 && c <= 0xDBFF).length,
        e.codeUnits.where((c) => c >= 0xDC00 && c <= 0xDFFF).length);
    expect(chatQuoteLen, lessThanOrEqualTo(60), reason: 'database.rules.json re/text');
  });

  test('messages read their reply; a bad or missing one is just no reply', () {
    final base = {'uid': 'u2', 'name': 'Út Hiền', 'level': 22, 'text': 'ok', 'at': 5};
    final a = ChatMsg.fromMap('k', {
      ...base,
      're': {'id': 'x', 'uid': 'u1', 'name': 'Bác Tư', 'text': 'đm lúa'},
    })!;
    expect(a.re!.name, 'Bác Tư');
    expect(a.re!.text, '** lúa', reason: 'starred like any text');
    expect(ChatMsg.fromMap('k', base)!.re, isNull);
    expect(ChatMsg.fromMap('k', {...base, 're': {'id': 3}})!.re, isNull);
    expect(ChatMsg.fromMap('k', {...base, 're': 'junk'})!.text, 'ok');
  });
}
