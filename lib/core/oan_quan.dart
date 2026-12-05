// Ô ăn quan (Hội làng, 1.19): the folk game against the computer.
//
// Twelve squares in a ring: 0 and 6 are the quan squares (each starts with
// one quan, worth 10, and no stones), 1..5 are the player's row (bottom,
// left to right) and 7..11 the computer's (top, right to left). A move picks
// up every stone in one of your own squares and sows them one by one in
// either direction. After the last stone:
//  * the next square has stones (and is not a quan square): pick them up
//    and keep sowing;
//  * the next square is a quan square: the turn ends;
//  * the next square is empty: take everything in the square after it
//    (stones, and the quan if it is there), then if the square after that is
//    empty again take the one after it, and so on; nothing to take ends the
//    turn.
// A side with an empty row at its turn puts back one stone a square from
// what it has taken (5 points); if it has fewer, the game ends. The game
// also ends when both quan squares are empty: each side then takes the
// stones left on its own row. Most points wins.

import 'dart:math' as math;

class OanQuan {
  /// Stones in each of the 12 squares.
  final List<int> s;

  /// Whether quan square 0 / 6 still holds its quan.
  final List<bool> quan;

  /// Points taken by the player (0) and the computer (1).
  final List<int> score;

  /// Whose turn: 0 the player, 1 the computer.
  int turn;
  bool over;

  OanQuan()
      : s = [0, 5, 5, 5, 5, 5, 0, 5, 5, 5, 5, 5],
        quan = [true, true],
        score = [0, 0],
        turn = 0,
        over = false;

  OanQuan._(this.s, this.quan, this.score, this.turn, this.over);

  OanQuan copy() => OanQuan._(List.of(s), List.of(quan), List.of(score), turn, over);

  static bool isQuan(int i) => i == 0 || i == 6;

  /// The squares of [side]'s row.
  static List<int> row(int side) => side == 0 ? const [1, 2, 3, 4, 5] : const [7, 8, 9, 10, 11];

  bool _hasQuan(int i) => i == 0 ? quan[0] : (i == 6 ? quan[1] : false);

  /// Points sitting in square [i] (a quan counts 10).
  int worth(int i) => s[i] + (_hasQuan(i) ? 10 : 0);

  /// Moves [side] may make: (square, direction ±1).
  List<(int, int)> moves([int? side]) => [
        for (final i in row(side ?? turn))
          if (s[i] > 0) ...[(i, 1), (i, -1)],
      ];

  /// Plays square [sq] in direction [dir] for whoever's turn it is. Calls
  /// [step] after each stone sown or square taken (for the animation), with
  /// the square it touched. Returns the points taken.
  int play(int sq, int dir, {void Function(int at, bool took)? step}) {
    assert(!over && row(turn).contains(sq) && s[sq] > 0 && (dir == 1 || dir == -1));
    final me = turn;
    final before = score[me];
    var hand = s[sq];
    s[sq] = 0;
    var pos = sq;
    var guard = 0;
    while (guard++ < 400) {
      while (hand > 0) {
        pos = (pos + dir) % 12;
        s[pos]++;
        hand--;
        step?.call(pos, false);
      }
      final next = (pos + dir) % 12;
      if (isQuan(next)) break;
      if (s[next] > 0) {
        hand = s[next];
        s[next] = 0;
        pos = next;
        step?.call(pos, false);
        continue;
      }
      // empty: take the square after it, and keep taking over empty gaps
      var gap = next;
      while (true) {
        final t = (gap + dir) % 12;
        final w = worth(t);
        if (w == 0) break;
        score[me] += w;
        s[t] = 0;
        if (t == 0) quan[0] = false;
        if (t == 6) quan[1] = false;
        step?.call(t, true);
        final e = (t + dir) % 12;
        if (worth(e) != 0) break;
        gap = e;
      }
      break;
    }
    _next();
    return score[me] - before;
  }

  void _next() {
    if (worth(0) == 0 && worth(6) == 0) return _end();
    turn = 1 - turn;
    final r = row(turn);
    if (r.every((i) => s[i] == 0)) {
      if (score[turn] < 5) return _end();
      score[turn] -= 5;
      for (final i in r) {
        s[i] = 1;
      }
    }
  }

  void _end() {
    for (final side in [0, 1]) {
      for (final i in row(side)) {
        score[side] += s[i];
        s[i] = 0;
      }
    }
    over = true;
  }

  /// 0 the player won, 1 the computer, -1 a draw; null while playing.
  int? get winner => !over ? null : (score[0] == score[1] ? -1 : (score[0] > score[1] ? 0 : 1));

  /// The computer's move: looks one reply ahead; [rng] below [slip] makes
  /// it play a random move instead, so it can be beaten.
  (int, int) bestMove(math.Random rng, {double slip = .2}) {
    final ms = moves();
    if (rng.nextDouble() < slip) return ms[rng.nextInt(ms.length)];
    final me = turn;
    var best = ms.first;
    var bestV = -1e9;
    for (final m in ms) {
      final g = copy();
      g.play(m.$1, m.$2);
      var v = (g.score[me] - g.score[1 - me]) - (score[me] - score[1 - me]) + 0.0;
      if (!g.over && g.turn != me) {
        var reply = -1e9;
        for (final r in g.moves()) {
          final h = g.copy();
          h.play(r.$1, r.$2);
          final rv = (h.score[1 - me] - h.score[me]) - (g.score[1 - me] - g.score[me]) + 0.0;
          if (rv > reply) reply = rv;
        }
        if (reply > -1e9) v -= .8 * reply;
      } else if (g.over) {
        v += (g.winner == me ? 50 : (g.winner == -1 ? 0 : -50));
      }
      v += rng.nextDouble() * .01; // ties: not always the same square
      if (v > bestV) {
        bestV = v;
        best = m;
      }
    }
    return best;
  }
}
