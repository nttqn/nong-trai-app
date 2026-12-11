// The main (and only) game screen: pannable farm map + HUD + panels.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../core/avatars.dart';
import '../core/defs.dart';
import '../core/farm.dart';
import '../core/quests.dart';
import '../core/daynight.dart';
import '../core/weather.dart';
import '../render/far_land.dart' show dockX;
import '../render/farm_painter.dart';
import '../render/ground.dart' show waterDeep;
import '../render/iso.dart' show clearTextCache;
import '../render/night.dart';
import '../app_version.dart';
import '../services/ads.dart';
import '../services/analytics.dart';
import '../core/chat.dart';
import '../services/chat.dart';
import '../services/cloud.dart';
import '../services/leaderboard.dart';
import '../services/notify.dart';
import '../services/purchase.dart';
import '../services/save.dart';
import '../services/display.dart';
import '../services/game_time.dart';
import '../services/sound.dart';
import '../core/memories.dart';
import 'album_sheet.dart';
import 'avatar.dart';
import 'bond_sheet.dart';
import 'friends_sheet.dart';
import 'ocop_sheet.dart';
import 'calendar_sheet.dart';
import 'chat_sheet.dart';
import 'cloud_tile.dart';
import 'extras.dart';
import 'far_sheet.dart';
import 'leaderboard_sheet.dart';
import 'contest_sheet.dart';
import 'hoi_sheet.dart';
import 'kite.dart';
import 'truck_sheet.dart';
import 'world_map.dart';
import '../services/friends.dart';
import '../services/neighbors.dart';
import '../services/rank_prizes.dart';
import '../services/update.dart';
import 'paid_sheet.dart';
import 'panels.dart';
import 'quest_sheet.dart';
import 'river_sheet.dart';
import 'trader_sheet.dart';
import 'cho_noi_sheet.dart';
import 'mua_vu_sheet.dart';
import '../services/review.dart';
import '../services/share.dart';
import 'week_sheet.dart';
import 'sheets.dart';
import 'tidy_dialog.dart';
import 'todo_sheet.dart';
import 'widgets.dart';

/// Mùa Lúa Chín's Facebook page (Menu and docs/).
const fanpageUrl = 'https://www.facebook.com/profile.php?id=61597094519460';

class FarmScreen extends StatefulWidget {
  final Farm farm;
  final SaveService save;
  const FarmScreen(this.farm, this.save, {super.key});
  @override
  State<FarmScreen> createState() => _FarmScreenState();
}

class _FarmScreenState extends State<FarmScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  Farm get farm => widget.farm;
  late final Ticker _ticker;
  final _clock = ValueNotifier(0.0);
  final _view = ViewState();
  final _cache = GroundCache();
  final _tc = TransformationController();
  bool _placedCamera = false;
  Size _screen = Size.zero;

  Obj? _sel;
  int? _lotSel;
  String? _plantCrop;
  String? _placeType;
  Obj? _moving;
  String? _toast;
  bool _toastErr = false;
  Timer? _toastTimer, _hud;
  int _lastRev = -1;
  final List<int> _levelUps = [];
  bool _moonHinted = false;
  // the HUD's real height (rows come and go: event, fishing), so the moon
  // always hangs below the buttons
  final _hudKey = GlobalKey();
  double _hudH = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tc.addListener(() => _view.zoom = _tc.value.getMaxScaleOnAxis());
    // store screenshots on web: ?sheet=calendar|album|orders|shop|storage|map|chat
    // (?chat=demo fills the chat with sample lines instead of Firebase)
    if (kIsWeb && Uri.base.queryParameters['chat'] == 'demo') ChatService.instance.debugMessages = _demoChat();
    final demoUnread = kIsWeb ? int.tryParse(Uri.base.queryParameters['unread'] ?? '') : null;
    if (demoUnread != null) ChatService.instance.debugSetUnread(demoUnread);
    final demoSheet = kIsWeb ? Uri.base.queryParameters['sheet'] : null;
    if (demoSheet != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        farm.tickOrders(); // memories, festival orders
        switch (demoSheet) {
          case 'truck':
            _openTruck();
          case 'contest':
            _openContest();
          case 'bond':
            _openBond();
          case 'friends':
            _openFriends();
          case 'todo':
            _openTodo();
          case 'ocop':
            _openOcop();
          case 'more':
            _openMore();
          case 'calendar':
            _openCalendar();
          case 'album':
            _openAlbum();
          case 'orders':
            _openOrders();
          case 'storage':
            _openStorage();
          case 'map':
            _openMap();
          case 'lb':
            showFarmSheet(context, (_) => LeaderboardSheet(farm, board: LbBoard.wealth), height: .8);
          case 'full':
            _barnFull();
          case 'avatar':
            pickAvatar(context, farm);
          case 'chat':
            _openChat();
          case 'paid':
            _openPaidShop();
          case 'week':
            _openWeek();
          case 'river':
            _openRiver();
          case 'trader':
            _openTrader();
          case 'chonoi':
            _openChoNoi();
          case 'muavu':
            _openMuaVu();
          case 'projects':
            _openProjects();
          case 'far':
            _openFar();
          case 'fish':
            showFarmSheet(context, (_) => FishBoardSheet(farm), height: .86);
        }
      });
    }
    farm.onLevelUp = (l) {
      _levelUps.add(l);
      Analytics.instance.levelUp(l);
      // kèm cặp: a đệ tử's milestone pays at once (after this action ends)
      if (farm.mentorAccepted && FarmMentor.milestones.contains(l)) {
        Future.microtask(() async => Neighbors.instance.addInbox(await Friends.instance.mentorRound(farm)));
      }
    };
    AdsService.instance.playerLevel = () => farm.level;
    farm.onEvent = (name, params) {
      Analytics.instance.log(name, params);
      if (name == 'order_delivered') AdsService.instance.onOrderDelivered(farm.level);
    };
    CloudSave.instance.addListener(_onCloud);
    unawaited(ChatService.instance.watch()); // no-op until Firebase is up
    Neighbors.instance.addListener(_onNeighbors);
    PurchaseService.instance.message.addListener(_onPurchaseMessage);
    RankPrizes.instance.news.addListener(_onRankNews);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onCloud();
      _loadErrorNotice();
      UpdateService.instance.check(context, () => widget.save.saveNow(farm));
      unawaited(ReviewService.instance.init());
      Neighbors.instance.watchStalls(farm);
      Future.delayed(const Duration(milliseconds: 1500), _maybeLoginGift);
    });
    farm.onSound = (c) => SoundService.instance.play(c);
    _ticker = createTicker((e) {
      final prev = _clock.value;
      _clock.value = e.inMicroseconds / 1e6;
      if (kIsWeb && prev < 12 && prev.floor() != _clock.value.floor()) clearTextCache();
      if (farm.fx.isNotEmpty) {
        for (final f in farm.fx) {
          _view.floats.add(FloatFx(f, _clock.value + (f.xp ? .25 : 0)));
        }
        farm.fx.clear();
      }
      if (farm.rev != _lastRev) {
        if (farm.tutCheck()) SoundService.instance.play('quest');
        _lastRev = farm.rev;
        widget.save.schedule(farm);
        if (mounted) setState(() {});
        if (_levelUps.isNotEmpty) _showLevelUp();
      }
    })..start();
    SoundService.instance.setNight(nightAt(farm.now()) > .5);
    _hud = Timer.periodic(const Duration(seconds: 1), (_) {
      farm.tickOrders();
      SoundService.instance.setNight(nightAt(farm.now()) > .5);
      if (farm.moonGiftReady && !_moonHinted && _toast == null && !(kIsWeb && Uri.base.queryParameters['shot'] != null)) {
        _moonHinted = true;
        _say('🌕 Đêm rằm trăng sáng! Chạm vào ông trăng để trông trăng nhận quà');
      }
      _traderNotice();
      _luckyNotice();
      _festivalNotice();
      _bondNotice();
      _memoryCard();
      // a villager buys a new player's unsold stall: pay it while playing
      // (pull keeps its own 5-minute gate, so no extra reads per second)
      if (farm.stalls.any(farm.stallBotDue)) Neighbors.instance.pull(farm);
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    CloudSave.instance.removeListener(_onCloud);
    Neighbors.instance.removeListener(_onNeighbors);
    Neighbors.instance.unwatchStalls();
    PurchaseService.instance.message.removeListener(_onPurchaseMessage);
    RankPrizes.instance.news.removeListener(_onRankNews);
    _ticker.dispose();
    _hud?.cancel();
    _toastTimer?.cancel();
    widget.save.saveNow(farm);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    // A full-screen ad pauses and resumes the app: the local save still
    // happens, the network round (upload, inbox, listeners) does not.
    final ad = AdsService.instance.inFullScreen;
    if (s == AppLifecycleState.paused || s == AppLifecycleState.inactive) {
      GameTime.keep();
      final saved = widget.save.saveNow(farm);
      if (s == AppLifecycleState.paused && !ad) {
        ChatService.instance.unwatch();
        Neighbors.instance.unwatchStalls();
        NotifyService.instance.scheduleFor(farm);
        // uploads wait up to ten minutes; leaving the game sends what's due
        saved.then((_) => CloudSave.instance.flush(leaving: true));
      }
    } else if (s == AppLifecycleState.resumed) {
      NotifyService.instance.cancelAll();
      if (ad) return;
      unawaited(ChatService.instance.watch());
      Neighbors.instance.pull(farm);
      Neighbors.instance.watchStalls(farm);
      RankPrizes.instance.settle(farm);
      _maybeLoginGift();
    }
  }

  // ---------------------------------------------------------------- daily gift
  bool _giftOpen = false;

  /// Today's login gift, once the tutorial is over and nothing else is up.
  /// The saved farm could not be read: say so (it is parked, not lost).
  Future<void> _loadErrorNotice() async {
    final err = widget.save.loadError;
    if (err == null || !mounted) return;
    widget.save.loadError = null;
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: cream,
        title: const Text('Chưa đọc được nông trại cũ', style: TextStyle(fontWeight: FontWeight.w900, color: brown)),
        content: SelectableText(
            'Bản lưu cũ vẫn được cất giữ an toàn trên máy, bản cập nhật sau sẽ tự lấy lại. '
            'Nếu đã đăng nhập, hãy chọn "Bản trên mây" khi được hỏi.\n\nMã lỗi (gửi cho nhà phát triển):\n$err',
            style: const TextStyle(color: brown)),
        actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Đã hiểu'))],
      ),
    );
  }

  Future<void> _maybeLoginGift() async {
    if (!mounted || _giftOpen || _askingCloud || farm.tutActive || farm.loginClaimed) {
      if (mounted && !farm.tutActive && farm.level >= 2) NotifyService.instance.askOnce();
      return;
    }
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _giftOpen = true;
    await showLoginGift(context, farm);
    _giftOpen = false;
    if (mounted) setState(() {});
    if (farm.level >= 2) NotifyService.instance.askOnce();
  }

  // ---------------------------------------------------------------- feedback
  void _report(String? err, {String? ok}) {
    if (err != null) {
      _say(err, error: true);
      SoundService.instance.play('error');
      HapticFeedback.lightImpact();
    } else if (ok != null) {
      _say(ok);
    }
    setState(() {});
  }

  /// A weekly leaderboard place prize was given.
  void _onRankNews() {
    final m = RankPrizes.instance.news.value;
    if (m == null || !mounted) return;
    RankPrizes.instance.news.value = null;
    _say(m);
  }

  void _say(String s, {bool error = false}) {
    _toastTimer?.cancel();
    setState(() {
      _toast = s;
      _toastErr = error;
    });
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  Future<void> _showLevelUp() async {
    final l = _levelUps.removeAt(0);
    _levelUps.clear();
    SoundService.instance.play('levelup');
    final unlocked = <String>[
      for (final c in crops.values)
        if (c.level == l) '🌱 ${c.name}',
      for (final b in buildings.values)
        if (b.level == l && b.kind != BKind.obstacle && b.kind != BKind.paddy && b.kind != BKind.bed)
          '${b.kind == BKind.project ? '🏛️' : '🏗️'} ${b.name}',
      for (final f in fishes.values)
        if (f.level == l) '🐟 ${f.name}',
      if (l == farOpenLevel) '⛵ Bến đò sang cù lao',
      for (final r in recipes.values)
        if (r.level == l) '🍳 ${item(r.product).name}',
    ];
    var happy = false;
    await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('🎉 Lên cấp $l!', textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900, color: brown)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Coin(20 * l, size: 18),
          const SizedBox(height: 10),
          if (unlocked.isNotEmpty) ...[
            const Text('Mở khóa mới:', style: TextStyle(fontWeight: FontWeight.w800, color: brownLight)),
            const SizedBox(height: 4),
            for (final u in unlocked) Text(u, style: const TextStyle(color: brown, fontWeight: FontWeight.w600)),
          ],
        ]),
        actions: [
          Center(
            child: Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              ValueListenableBuilder<bool>(
                valueListenable: AdsService.instance.rewardedReady,
                builder: (_, ready, _) => ready
                    ? PillButton('📺 Nhân đôi',
                        color: gold,
                        leading: Coin(20 * l, size: 12, color: Colors.white),
                        onTap: () async {
                          Navigator.pop(c);
                          if (await AdsService.instance.showRewarded('levelup_double')) farm.bonusCoins(20 * l);
                        })
                    : const SizedBox.shrink(),
              ),
              Builder(
                builder: (bc) => PillButton('📤 Khoe',
                    color: const Color(0xFF1E88E5),
                    onTap: () => ShareService.instance.share(
                          kind: 'level',
                          origin: bc,
                          headline: '🎉 Lên cấp $l!',
                          detail: farm.name.isEmpty ? 'Nông trại của mình' : 'Nông trại ${farm.name}',
                          text: 'Nông trại của mình vừa lên cấp $l trong Mùa Lúa Chín 🌾 '
                              'Trồng lúa, nuôi gà, câu cá, đón hội làng. Vào chơi cùng mình nhé!',
                        )),
              ),
              PillButton('Tuyệt vời!', onTap: () {
                happy = true;
                Navigator.pop(c);
              }),
            ]),
          ),
        ],
      ),
    );
    // the store's rating card, rarely (ReviewService), only after
    // "Tuyệt vời!": not over an ad, a share or the next level-up
    if (!happy || !mounted || _levelUps.isNotEmpty || farm.tutStep != null) return;
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted && _levelUps.isEmpty) unawaited(ReviewService.instance.maybeAsk(l));
  }

  // ---------------------------------------------------------------- neighbours
  bool _showingVisits = false;

  Future<void> _onNeighbors() async {
    final nb = Neighbors.instance;
    if (!mounted || _showingVisits || nb.inbox.isEmpty) return;
    _showingVisits = true;
    final lines = List<String>.of(nb.inbox);
    nb.inbox.clear();
    SoundService.instance.play('quest');
    await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('📬 Tin trong làng', style: TextStyle(fontWeight: FontWeight.w900, color: brown)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(l, style: const TextStyle(color: brown, fontWeight: FontWeight.w600)),
            ),
          const SizedBox(height: 4),
          const Text('Đặt bù nhìn, nuôi chó giữ nhà để bắt kẻ hái trộm!', style: TextStyle(color: brownLight, fontSize: 12.5)),
        ]),
        actions: [Center(child: PillButton('Biết rồi', onTap: () => Navigator.pop(c)))],
      ),
    );
    _showingVisits = false;
    if (Neighbors.instance.inbox.isNotEmpty) _onNeighbors();
  }

  void _openMap() {
    SoundService.instance.play('tap');
    _select(null);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (ctx) => WorldMapScreen(farm, onNameNeeded: () => askFarmName(ctx, farm))),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  // ---------------------------------------------------------------- cloud
  bool _askingCloud = false;
  String? _cloudMsg;

  void _onCloud() {
    final cs = CloudSave.instance;
    if (!mounted) return;
    // Firebase ready: start counting new chat messages
    if (cs.available && WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused) {
      unawaited(ChatService.instance.watch());
    }
    if (cs.message != null && cs.message != _cloudMsg) {
      _cloudMsg = cs.message;
      _say(cs.message!, error: true);
    }
    if (cs.conflict != null && !_askingCloud) _askCloud();
    if (!cs.busy && cs.user != null && cs.lastSync != null && cs.conflict == null && !_recoverChecked) {
      _recoverChecked = true;
      unawaited(_maybeRecover());
    }
  }

  bool _recoverChecked = false;

  /// The farm on screen is far below this account's leaderboard row: the
  /// saved farm was lost (2026-11-05 update). Offer to rebuild it once.
  Future<void> _maybeRecover() async {
    if (farm.recovered) return;
    final row = await Leaderboard.instance.mine();
    if (row == null || !mounted || row.level < farm.level + FarmRecover.recoverMinGap) return;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (d) => AlertDialog(
        backgroundColor: cream,
        title: const Text('Khôi phục nông trại', style: TextStyle(fontWeight: FontWeight.w900, color: brown)),
        content: Text(
            'Bảng xếp hạng ghi nông trại "${row.name}" của bạn đã đạt cấp ${row.level}, nhưng bản lưu bị mất trong lần cập nhật trước. '
            'Xin lỗi bạn!\n\nKhôi phục: cấp ${row.level}, ${houseLevels[row.house.clamp(0, houseLevels.length - 1)].name}, '
            '${row.projects()} công trình làng, đất theo cấp, cùng ${fmtNum(FarmRecover.recoverCoins(row.level))} xu để xây lại ruộng vườn, chuồng trại.',
            style: const TextStyle(color: brown)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Để sau')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Khôi phục')),
        ],
      ),
    );
    if (ok != true || !mounted) {
      _recoverChecked = false; // ask again next time the cloud settles
      return;
    }
    setState(() {
      farm.recoverFrom(
          lvl: row.level, houseLv: row.house, projectCount: row.projects(), orders: row.orders, farmName: row.name);
    });
    await widget.save.saveNow(farm);
    await CloudSave.instance.flush();
    _say('Đã khôi phục nông trại cấp ${row.level}!');
  }

  Future<void> _askCloud() async {
    final cs = CloudSave.instance;
    final c = cs.conflict;
    if (c == null) return;
    _askingCloud = true;
    final when = DateTime.fromMillisecondsSinceEpoch(c.info.savedAt);
    String ago(DateTime t) {
      final d = DateTime.now().difference(t);
      if (d.inMinutes < 1) return 'vừa xong';
      if (d.inHours < 1) return '${d.inMinutes} phút trước';
      if (d.inDays < 1) return '${d.inHours} giờ trước';
      return '${d.inDays} ngày trước';
    }

    Widget option(String title, String sub, VoidCallback onTap, Color color) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                  Text(sub, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                ]),
              ),
            ),
          ),
        );
    final cloud = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (d) => AlertDialog(
        backgroundColor: cream,
        title: const Text('Chọn nông trại', style: TextStyle(fontWeight: FontWeight.w900, color: brown)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Tài khoản ${cs.who} đã có một nông trại khác với nông trại trên máy này. Giữ bản nào? Bản còn lại sẽ bị thay thế.',
              style: const TextStyle(color: brown)),
          option('☁️ Bản trên mây', 'Cấp ${c.info.level} · lưu ${ago(when)}', () => Navigator.pop(d, true), green),
          option('📱 Bản trên máy này', 'Cấp ${farm.level} · đang chơi', () => Navigator.pop(d, false), const Color(0xFF8D6E4C)),
        ]),
      ),
    );
    _askingCloud = false;
    if (cloud == true) {
      await cs.takeCloud();
    } else {
      await cs.keepLocal();
      if (mounted) _say('Đã lưu nông trại này lên tài khoản');
    }
  }

  // ---------------------------------------------------------------- camera
  void _placeCamera(Size s) {
    if (_placedCamera || s.isEmpty) return;
    _placedCamera = true;
    final q = kIsWeb ? Uri.base.queryParameters : const <String, String>{};
    final scale = double.tryParse(q['zoom'] ?? '') ?? (s.width / 560).clamp(.55, 1.3);
    final focus = _view.iso.p(double.tryParse(q['fx'] ?? '') ?? (farm.land == 1 ? 9 : 12),
        double.tryParse(q['fy'] ?? '') ?? (farm.land == 1 ? farY + 18.0 : 9));
    _tc.value = Matrix4.identity()
      ..translateByDouble(s.width / 2 - focus.dx * scale, s.height * .46 - focus.dy * scale, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  (int, int) _viewCenterTile() {
    final p = _tc.toScene(Offset(_screen.width / 2, _screen.height * .45));
    final (gx, gy) = _view.iso.toGrid(p);
    return (gx.floor(), gy.floor());
  }

  // ---------------------------------------------------------------- swipe
  // Drag starting on a ripe field harvests every ripe field the finger
  // passes over; in planting mode, a drag from an empty field sows them.
  // The map does not pan during such a drag.
  int _pointers = 0;
  bool _swiping = false;
  bool _swipePlant = false;
  Obj? _swipeStart;
  Offset? _swipeDownAt, _swipeLast;
  Matrix4? _swipeCam;
  final Set<int> _swiped = {};
  String? _swipeErr;

  bool _swipeable(Obj? o, {required bool plant}) {
    if (o == null || (o.def.kind != BKind.paddy && o.def.kind != BKind.bed)) return false;
    if (plant) {
      final c = _plantCrop == null ? null : crops[_plantCrop];
      return c != null && o.crop == null && farm.cropFits(o, c);
    }
    return o.crop != null && farm.isReady(o);
  }

  void _swipeDown(PointerDownEvent e) {
    _pointers++;
    if (_pointers > 1 || _placeType != null || _moving != null) {
      _swipeStart = null; // pinch zoom
      return;
    }
    final o = hitTest(farm, e.localPosition, _view);
    _swipePlant = _plantCrop != null && _swipeable(o, plant: true);
    _swipeStart = _swipePlant || _swipeable(o, plant: false) ? o : null;
    _swipeDownAt = e.position;
    _swipeLast = e.localPosition;
    _swipeCam = _tc.value.clone();
  }

  void _swipeMove(PointerMoveEvent e) {
    if (_pointers > 1) return;
    if (!_swiping) {
      final start = _swipeStart;
      if (start == null || (e.position - _swipeDownAt!).distance < 10) return;
      // it is a swipe: keep the map still and start with the first field
      _swiped.clear();
      _swipeErr = null;
      _tc.value = _swipeCam!;
      setState(() => _swiping = true);
      _swipeAct(start);
    } else if (_swipeCam != null) {
      _tc.value = _swipeCam!;
    }
    // walk the finger's path in small steps so no field is skipped
    final from = _swipeLast!, to = e.localPosition;
    final steps = math.max(1, ((to - from).distance / 6).ceil());
    for (var i = 1; i <= steps; i++) {
      final p = Offset.lerp(from, to, i / steps)!;
      final o = hitTest(farm, p, _view);
      if (o != null && !_swiped.contains(o.id) && _swipeable(o, plant: _swipePlant)) _swipeAct(o);
    }
    _swipeLast = to;
  }

  void _swipeAct(Obj o) {
    if (_swipeErr != null) return;
    _swiped.add(o.id);
    final err = _swipePlant ? farm.plant(o, _plantCrop!) : farm.harvest(o);
    if (err != null) {
      _swipeErr = err;
      _report(err);
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _swipeEnd(PointerEvent e) {
    _pointers = math.max(0, _pointers - 1);
    if (_pointers > 0) return;
    _swipeStart = null;
    if (_swiping) {
      setState(() => _swiping = false);
      if (_swiped.length > 1 && _swipeErr == null) {
        _say(_swipePlant ? 'Đã gieo ${_swiped.length} ô' : 'Đã thu hoạch ${_swiped.length} ô');
      }
    }
  }

  // ---------------------------------------------------------------- taps
  void _tap(Offset p) {
    final (gxf, gyf) = _view.iso.toGrid(p);
    final gx = gxf.floor(), gy = gyf.floor();
    if (_placeType != null || _moving != null) {
      final d = bdef(_placeType ?? _moving!.type);
      setState(() {
        final (fw, fh) = _view.ghostFlip && Farm.canFlip(d.id) ? (d.h, d.w) : (d.w, d.h);
        _view.ghostX = Farm.snapX(d.id, (gx - (fw - 1) / 2).round());
        // a raft goes on the canal: a tap near it is meant for it
        if (FarmFar.isRaft(d.id) && (gx - farCanalX).abs() <= 2) _view.ghostX = farCanalX;
        _view.ghostY = (gy - (fh - 1) / 2).round();
      });
      return;
    }
    final o = hitTest(farm, p, _view);
    if (_plantCrop != null) {
      if (o != null && (o.def.kind == BKind.paddy || o.def.kind == BKind.bed)) {
        if (o.crop == null) {
          final c = crops[_plantCrop]!;
          if (farm.cropFits(o, c)) {
            final err = farm.plant(o, _plantCrop!);
            if (err != null) _report(err);
            return;
          }
        } else if (farm.isReady(o)) {
          _report(farm.harvest(o));
          return;
        } else {
          return;
        }
      }
      setState(() => _plantCrop = null);
    }
    if (farm.land == 1) {
      // the landing in front of the cù lao: back home
      if (o == null && gx >= 6 && gx <= 9 && gy >= farY + farSize && gy <= farY + farSize + 1) {
        _openFar();
        return;
      }
    } else if (o == null && ((gx >= dockX - 1 && gx <= dockX + 1 && gy >= -1 && gy <= 1 && farm.level >= farOpenLevel - 10) || (gy < -1 && gx >= 13 && gx < mapSize))) {
      // the ferry landing, or the far bank
      _openFar();
      return;
    }
    // the trader's boat tied up at the landing east of the bridge
    if (farm.land == 0 && o == null && gy <= 1 && gy >= -1 && gx >= 13 && gx <= 16 && farm.traderHere) {
      _openTrader();
      return;
    }
    // the river along the top of the map: go fishing
    if (farm.land == 0 && o == null && gy <= 1 && gy >= -1 && gx >= 0 && gx < mapSize) {
      _openRiver();
      return;
    }
    if (o == null) {
      if (Farm.inside(gx, gy) &&
          !farm.owned(gx, gy) && Farm.terrain(gx, gy) != 'water') {
        SoundService.instance.play('tap');
        _select(null, lot: Farm.lotOf(gx, gy));
      } else {
        _select(null);
      }
      return;
    }
    if (!farm.owned(o.x, o.y) && o.def.kind == BKind.obstacle) {
      _select(null, lot: Farm.lotOf(o.x, o.y));
      return;
    }
    // quick actions on ready things
    switch (o.def.kind) {
      case BKind.paddy || BKind.bed:
        if (o.crop != null && farm.isReady(o)) {
          final err = farm.harvest(o);
          _report(err);
          if (err == null) {
            // stay in a "harvest then replant" flow
            _select(o);
          }
          return;
        }
      case BKind.pen:
        if (farm.isReady(o)) {
          _report(farm.collect(o));
          _select(o);
          return;
        }
      case BKind.pond:
        if (o.crop != null && farm.isReady(o)) {
          _report(farm.catchFish(o));
          _select(o);
          return;
        }
      case BKind.tree:
        if (farm.isReady(o)) {
          _report(farm.pickTree(o));
          _select(o);
          return;
        }
      case BKind.factory:
        if (farm.readyJobs(o) > 0) _report(farm.collectJobs(o));
      case BKind.deco when o.type == 'san_phoi':
        farm.settleYard();
        if (farm.yardDone) {
          _report(farm.collectYard());
        } else if (farm.yardRainSoon) {
          _report(farm.coverYard(true), ok: 'Đã che bạt, mưa không sợ ướt thóc');
        } else if (farm.yardCover && farm.weather != Weather.rain && farm.yard.isNotEmpty) {
          _report(farm.coverYard(false), ok: 'Phơi thóc tiếp');
        }
      default:
    }
    if (o != _sel) {
      final a = o.def.kind == BKind.pen && o.count > 0 ? animalForPen(o.type) : null;
      SoundService.instance.play(a?.id ?? 'tap', volume: a != null ? .6 : 1);
    }
    _select(o);
  }

  void _select(Obj? o, {int? lot}) {
    setState(() {
      _sel = o;
      _view.selected = o;
      _lotSel = lot;
    });
  }

  void _startPlace(String type) {
    final (cx, cy) = _viewCenterTile();
    final d = bdef(type);
    setState(() {
      _select(null);
      _plantCrop = null;
      _placeType = type;
      _view.ghostType = type;
      _view.ghostFlip = false;
      _view.ghostX = Farm.snapX(d.id, cx - d.w ~/ 2);
      _view.ghostY = cy - d.h ~/ 2;
      if (FarmFar.isRaft(type)) _view.ghostX = farCanalX; // only on the canal
      _nudgeGhost(type);
    });
  }

  /// Move the ghost to the nearest valid spot so the first preview is useful.
  void _nudgeGhost(String type, {int? ignore}) {
    final sx = _view.ghostX, sy = _view.ghostY;
    for (var r = 0; r < 14; r++) {
      for (var dx = -r; dx <= r; dx++) {
        for (var dy = -r; dy <= r; dy++) {
          if (math.max(dx.abs(), dy.abs()) != r) continue;
          if (farm.canPlace(type, sx + dx, sy + dy, ignore: ignore, flip: _view.ghostFlip && Farm.canFlip(type))) {
            _view.ghostX = sx + dx;
            _view.ghostY = sy + dy;
            return;
          }
        }
      }
    }
  }

  void _confirmPlace() {
    if (_moving != null) {
      final err = farm.move(_moving!, _view.ghostX, _view.ghostY, flip: _view.ghostFlip);
      if (err != null) return _report(err);
      final o = _moving!;
      _cancelPlace();
      _select(o);
      return;
    }
    final type = _placeType!;
    final err = farm.build(type, _view.ghostX, _view.ghostY, flip: _view.ghostFlip);
    if (err != null) return _report(err);
    final d = bdef(type);
    // keep placing plots/trees/decor in a row for convenience
    if ((d.kind == BKind.paddy || d.kind == BKind.bed || d.kind == BKind.deco) && farm.canBuy(type) == null) {
      setState(() => _nudgeGhost(type));
      return;
    }
    _cancelPlace();
    final placed = farm.objs.last;
    if (placed.type == type) _select(placed);
  }

  void _cancelPlace() {
    setState(() {
      _placeType = null;
      _moving = null;
      _view.ghostType = null;
      _view.moving = null;
    });
  }

  /// Xoay while placing or moving: the preview turns where it is, and a
  /// non-square one keeps the same centre as near as the grid allows.
  void _turnGhost() {
    final d = bdef(_placeType ?? _moving!.type);
    SoundService.instance.play('tap');
    setState(() {
      final (fw, fh) = _view.ghostFlip ? (d.h, d.w) : (d.w, d.h);
      _view.ghostFlip = !_view.ghostFlip;
      _view.ghostX += (fw - fh) ~/ 2;
      _view.ghostY += (fh - fw) ~/ 2;
    });
  }

  void _startMove(Obj o) {
    setState(() {
      _select(null);
      _moving = o;
      _view.moving = o;
      _view.ghostFlip = o.flip;
      _view.ghostX = o.x;
      _view.ghostY = o.y;
    });
  }

  // ---------------------------------------------------------------- sheets
  Future<void> _openShop() async {
    SoundService.instance.play('tap');
    _select(null);
    final type = await showFarmSheet<String>(context, (_) => ShopSheet(farm));
    if (type != null) _startPlace(type);
  }

  void _openFar() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(
      context,
      (c) => FarSheet(farm, _report, () {
        Navigator.pop(c);
        _cross();
      }),
      height: .7,
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  /// Crossing the river: the screen fades to water, the bank changes, and
  /// it comes back.
  bool _crossing = false;
  Future<void> _cross() async {
    if (_crossing || !farm.farOpen) return;
    _cancelPlace();
    _select(null);
    SoundService.instance.play('splash');
    setState(() {
      _plantCrop = null;
      _crossing = true;
    });
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() {
      farm.land = 1 - farm.land;
      _view.land = farm.land;
      _view.floats.clear();
      _placedCamera = false;
      _placeCamera(_screen);
      _crossing = false;
    });
    Analytics.instance.log('far_cross', {'to': farm.land, 'level': farm.level});
  }

  Future<void> _openProjects() async {
    SoundService.instance.play('tap');
    _select(null);
    final type = await showFarmSheet<String>(context, (_) => ProjectsSheet(farm, _report), height: .8);
    if (type != null) _startPlace(type);
  }

  void _openStorage() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (c) => StorageSheet(farm, _report, onShop: () {
          Navigator.pop(c);
          _openPaidShop();
        }));
  }

  void _openOrders() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => OrdersSheet(farm, _report), height: .78);
  }

  void _openMenu() {
    SoundService.instance.play('tap');
    final snd = SoundService.instance;
    showFarmSheet(
      context,
      (c) => ListView(padding: const EdgeInsets.all(8), children: [
        StatefulBuilder(
          builder: (bc, set) => ListTile(
            dense: true,
            leading: Avatar(farm.avatarTag, size: 36),
            title: const Text('Ảnh đại diện', style: TextStyle(color: brown, fontWeight: FontWeight.w900)),
            subtitle: Text(farm.name.isEmpty ? 'Chọn ảnh hiện cạnh tên ở chat, bảng xếp hạng' : farm.name,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: brownLight, fontSize: 12)),
            trailing: const Icon(Icons.edit_rounded, color: brownLight),
            onTap: () async {
              if (await pickAvatar(bc, farm)) set(() {});
            },
          ),
        ),
        Builder(
          builder: (bc) => ListTile(
            dense: true,
            leading: const Text('📨', style: TextStyle(fontSize: 22)),
            title: const Text('Mời bạn bè cùng chơi', style: TextStyle(color: brown, fontWeight: FontWeight.w900)),
            subtitle: const Text('Gửi ảnh nông trại của bạn kèm link tải game',
                style: TextStyle(color: brownLight, fontSize: 12)),
            trailing: const Icon(Icons.share_rounded, color: Color(0xFF1E88E5)),
            onTap: () => _invite(bc),
          ),
        ),
        ListTile(
          dense: true,
          leading: const Icon(Icons.facebook, color: Color(0xFF1877F2), size: 26),
          title: const Text('Fanpage Facebook', style: TextStyle(color: brown, fontWeight: FontWeight.w900)),
          subtitle: const Text('Tin mới, sự kiện, góp ý cùng bà con',
              style: TextStyle(color: brownLight, fontSize: 12)),
          trailing: const Icon(Icons.open_in_new_rounded, color: brownLight),
          onTap: () {
            Navigator.pop(c);
            Analytics.instance.log('fanpage_open');
            launchUrl(Uri.parse(fanpageUrl), mode: LaunchMode.externalApplication).catchError((_) => false);
          },
        ),
        if (!kIsWeb)
          ListTile(
            dense: true,
            leading: const Text('⭐', style: TextStyle(fontSize: 22)),
            title: const Text('Đánh giá game', style: TextStyle(color: brown, fontWeight: FontWeight.w900)),
            subtitle: const Text('Chấm sao và góp ý trên cửa hàng, giúp game ngày càng hay hơn',
                style: TextStyle(color: brownLight, fontSize: 12)),
            trailing: const Icon(Icons.open_in_new_rounded, color: brownLight),
            onTap: () {
              Navigator.pop(c);
              ReviewService.instance.openStore();
            },
          ),
        const SheetHeader('Tài khoản và lưu nông trại'),
        const CloudTile(),
        ListTile(
          dense: true,
          title: const Text('🛍️ Cửa hàng, khôi phục giao dịch', style: TextStyle(color: brown, fontWeight: FontWeight.w700)),
          trailing: const Icon(Icons.chevron_right, color: brownLight),
          onTap: () {
            Navigator.pop(c);
            _openPaidShop();
          },
        ),
        const SheetHeader('Âm thanh'),
        ValueListenableBuilder<bool>(
          valueListenable: snd.musicOn,
          builder: (_, on, _) => SwitchListTile(
            dense: true,
            activeThumbColor: green,
            title: const Text('🎵 Nhạc nền đồng quê', style: TextStyle(color: brown, fontWeight: FontWeight.w700)),
            value: on,
            onChanged: (_) => snd.toggleMusic(),
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: snd.sfxOn,
          builder: (_, on, _) => SwitchListTile(
            dense: true,
            activeThumbColor: green,
            title: const Text('🔔 Hiệu ứng âm thanh', style: TextStyle(color: brown, fontWeight: FontWeight.w700)),
            value: on,
            onChanged: (_) => snd.toggleSfx(),
          ),
        ),
        const SheetHeader('Hiển thị'),
        ValueListenableBuilder<int>(
          valueListenable: DisplayService.instance.nightMode,
          builder: (_, m, _) => ListTile(
            dense: true,
            title: const Text('🌙 Cảnh đêm', style: TextStyle(color: brown, fontWeight: FontWeight.w700)),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Buổi tối (theo giờ điện thoại) làng tối dần. Chọn Dịu hoặc Tắt nếu thấy mỏi mắt.',
                  style: TextStyle(color: brown, fontSize: 12)),
              const SizedBox(height: 6),
              SegmentedButton<int>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                segments: [
                  for (var i = 0; i < 3; i++) ButtonSegment(value: i, label: Text(DisplayService.names[i])),
                ],
                selected: {m},
                onSelectionChanged: (v) {
                  DisplayService.instance.setNightMode(v.first);
                  if (mounted) setState(() {});
                },
              ),
            ]),
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: DisplayService.instance.rainOn,
          builder: (_, on, _) => SwitchListTile(
            dense: true,
            activeThumbColor: green,
            title: const Text('🌧️ Hiệu ứng mưa', style: TextStyle(color: brown, fontWeight: FontWeight.w700)),
            subtitle: const Text('Tắt nếu máy bị giật khi trời mưa. Mưa vẫn giúp cây lớn nhanh.',
                style: TextStyle(color: brown, fontSize: 12)),
            value: on,
            onChanged: (v) {
              DisplayService.instance.setRain(v);
              if (mounted) setState(() {});
            },
          ),
        ),
        const SheetHeader('Thông báo'),
        ValueListenableBuilder<bool>(
          valueListenable: NotifyService.instance.enabled,
          builder: (_, on, _) => SwitchListTile(
            dense: true,
            activeThumbColor: green,
            title: const Text('🔔 Nhắc khi lúa chín, có quà', style: TextStyle(color: brown, fontWeight: FontWeight.w700)),
            value: on,
            onChanged: (v) => NotifyService.instance.setEnabled(v),
          ),
        ),
        const SheetHeader('Hướng dẫn'),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '• Chạm ô ruộng/luống trống để gieo giống, chạm tiếp các ô khác để gieo nhanh.\n'
            '• Cây chín thì chạm để thu hoạch. Mọi thứ vẫn lớn khi bạn tắt game.\n'
            '• Thu hoạch nhanh: đặt ngón tay lên một ô đã chín rồi vuốt qua các ô bên cạnh. Đang chọn hạt giống thì vuốt từ ô trống để gieo hàng loạt.\n'
            '• 📅 Lịch làng chạy theo âm lịch thật: cây hợp mùa lớn nhanh hơn 15%, lễ hội (Tết, Trung thu, Tết cơm mới...) có đơn hàng riêng và quà trang trí.\n'
            '• Sân phơi thóc (cấp 3): gặt lúa xong thóc tự ra sân, phơi khô được thêm 50%. Thấy ☔ là sắp mưa, chạm để che bạt kẻo ướt thóc.\n'
            '• Lúa cho thóc và rơm: thóc nuôi gà vịt, xay ra gạo và cám; rơm nuôi trâu bò.\n'
            '• Trâu cho phân chuồng: bón cho cây đang lớn để rút ngắn một nửa thời gian.\n'
            '• Giao đơn hàng cho bà con để có nhiều xu và kinh nghiệm.\n'
            '• Góp xu và nông sản xây công trình nông thôn mới: mỗi công trình cho một lợi ích lâu dài.\n'
            '• Nâng cấp nhà để kho chứa được nhiều hơn. Mua thêm đất bằng biển "Mua đất".\n'
            '• Thời tiết (góc trên) đổi 3 giờ một lần: gieo lúc mưa thì cây lớn nhanh, nắng hạn thì chậm nếu thiếu trạm bơm, giếng.\n'
            '• Từ cấp 7 có chợ phiên: bày hàng thừa lên sạp (🛒 trong Kho) cho người chơi khác mua.\n'
            '• 🧺 Thu hết: một chạm lấy mọi thứ đã chín, đã xong. 🌱 Gieo lại: gieo đúng giống cũ vào ô trống, thả lại cá, cho chuồng ăn.\n'
            '• Sự kiện tuần (từ cấp 3, nút cạnh 🛍️): mỗi tuần một chủ đề, đủ điểm thì nhận quà, mốc cuối tặng đồ trang trí riêng. Thứ Hai đổi chủ đề.\n'
            '• 🎣 Câu cá (từ cấp 3): chạm vào dòng sông. Phao chìm thì giật cần, rồi chạm khi kim nằm trong vạch xanh.\n'
            '• ⛵ Thương lái (từ cấp 5): giờ chẵn ghe cập bến đầu cầu, neo một tiếng, mua hàng giá cao hơn chợ. Chạm vào ghe để bán.\n'
            '• ❤️ Bà con (từ cấp 4): giao đơn, biếu món họ thích, đón khách ghé nhà để thêm thân thiết. Đủ tim được nghe chuyện, nhận quà; từ 3 tim bà con giúp nhà mình lâu dài.\n'
            '• 🎖️ OCOP (từ cấp 6): làm nhiều một món thì món đó lên sao, mỗi sao bán đắt hơn 2% và làm nhanh hơn 1%.\n'
            '• ⭐ Từ cấp 10 nâng cấp được xưởng và chuồng (chạm vào xưởng, chuồng để xem).\n'
            '• 📨 Mời bạn bè (đầu menu này), 📤 Khoe khi lên cấp, nút chia sẻ ở thành tựu: gửi ảnh nông trại kèm link tải game.\n'
            '• Kéo hai ngón để phóng to/thu nhỏ bản đồ.\n'
            '• Đăng nhập bằng tài khoản Google (Gmail) ở mục Tài khoản trong menu này: nông trại gắn với tài khoản, cài lại game hay đổi máy vẫn còn nguyên.',
            style: TextStyle(color: brown, height: 1.45),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: TextButton(
            onPressed: () async {
              final yes = await showDialog<bool>(
                context: c,
                builder: (d) => AlertDialog(
                  title: const Text('Chơi lại từ đầu?'),
                  content: const Text('Toàn bộ nông trại hiện tại sẽ bị xóa, kể cả bản lưu trên mây.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Thôi')),
                    TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Xóa và chơi lại')),
                  ],
                ),
              );
              if (yes == true) {
                await widget.save.reset();
                await CloudSave.instance.wipeCloudFarm();
                SystemNavigator.pop();
              }
            },
            child: const Text('Chơi lại từ đầu', style: TextStyle(color: red)),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Center(
            child: Text('Mùa Lúa Chín · phiên bản $appVersion ($appBuild)',
                style: TextStyle(color: brownLight, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
      height: .75,
    );
  }

  Future<void> _onBack() async {
    if (_placeType != null || _moving != null) return _cancelPlace();
    if (_plantCrop != null) return setState(() => _plantCrop = null);
    if (_sel != null || _lotSel != null) return _select(null);
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: cream,
        title: const Text('Rời nông trại?'),
        content: const Text('Cây trồng và vật nuôi vẫn tiếp tục lớn khi bạn đi vắng.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Ở lại')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Thoát')),
        ],
      ),
    );
    if (yes == true) {
      await widget.save.saveNow(farm);
      SystemNavigator.pop();
    }
  }

  // ---------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final placing = _placeType != null || _moving != null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        backgroundColor: nightShade(farm.land == 1 ? waterDeep : const Color(0xFF9FCB63), farm),
        body: LayoutBuilder(builder: (context, cons) {
          _screen = cons.biggest;
          _view.land = farm.land;
          _placeCamera(_screen);
          return Stack(children: [
            Positioned.fill(
              // what a shared picture shows (services/share.dart)
              child: RepaintBoundary(
                key: ShareService.instance.shotKey,
                child: InteractiveViewer(
                transformationController: _tc,
                constrained: false,
                minScale: .4,
                maxScale: 2.6,
                boundaryMargin: const EdgeInsets.all(60),
                panEnabled: !_swiping,
                child: Listener(
                  onPointerDown: _swipeDown,
                  onPointerMove: _swipeMove,
                  onPointerUp: _swipeEnd,
                  onPointerCancel: _swipeEnd,
                  child: GestureDetector(
                    onTapUp: (d) => _tap(d.localPosition),
                    child: CustomPaint(
                      size: const Size(worldW, worldH),
                      painter: FarmPainter(farm, _view, _clock, _cache),
                    ),
                  ),
                ),
              ),
              ),
            ),
            // the night sky over the top of the screen; tap the moon to see
            // tonight's lunar day
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: SkyPainter(farm, _clock, _moonAt(context, cons.biggest))),
              ),
            ),
            // a kite over the village by day (core/farm_luck.dart)
            if (farm.kiteUp && nightAt(farm.now()) < .3 && _placeType == null && _moving == null && !farm.tutActive)
              KiteLayer(
                clock: _clock,
                width: cons.maxWidth,
                top: (_hudH > 0 ? _hudH : MediaQuery.of(context).padding.top + 160) + 10,
                onTap: _catchKite,
              ),
            if (SkyPainter.visible(farm))
              Positioned(
                left: _moonAt(context, cons.biggest).dx - 26,
                top: _moonAt(context, cons.biggest).dy - 26,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _tapMoon,
                  child: const SizedBox(width: 52, height: 52),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !_crossing,
                child: AnimatedOpacity(
                  opacity: _crossing ? 1 : 0,
                  duration: const Duration(milliseconds: 450),
                  child: Container(
                    color: waterDeep,
                    alignment: Alignment.center,
                    child: const Text('⛵ Chú Tám đang chở sang sông…',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
            ),
            Positioned(left: 0, right: 0, top: 0, child: SafeArea(key: _hudKey, child: _hudBar())),
            if (_toast != null)
              Positioned(
                left: 24,
                right: 24,
                top: MediaQuery.of(context).padding.top + 108,
                child: IgnorePointer(child: _toastView()),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (farm.tutActive && !placing)
                    TutorialBanner(farm, onSkip: _skipTutorial, onFinish: _finishTutorial),
                  if (_plantCrop != null) _modeBanner('🌱 Đang gieo ${crops[_plantCrop]!.name} (kho có ${fmtNum(farm.countOf(crops[_plantCrop]!.product))}) — chạm các ô trống',() => setState(() => _plantCrop = null)),
                  if (!placing && _sel != null && farm.objs.contains(_sel))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                      child: ObjPanel(farm, _sel!, PanelActions(_report, (c) => setState(() {
                            _plantCrop = c;
                            _select(null);
                          }), _startMove, () => _select(null), () => setState(() {}))),
                    ),
                  if (!placing && _lotSel != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                      child: LotPanel(farm, _lotSel!, _report, () => _select(null)),
                    ),
                  if (!placing && _sel == null && _lotSel == null && _plantCrop == null && !farm.tutActive) _doAllRow(),
                  placing ? _placeBar() : _bottomBar(),
                ]),
              ),
            ),
          ]);
        }),
      ),
    );
  }

  Widget _toastView() => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _toastErr ? const Color(0xEEB23B32) : const Color(0xEE3F7A1C),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(_toast!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5)),
        ),
      );

  /// Where the moon hangs: top right, below the HUD's buttons.
  Offset _moonAt(BuildContext context, Size screen) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final h = _hudKey.currentContext?.size?.height ?? 0;
      if (h > 0 && (h - _hudH).abs() > .5) setState(() => _hudH = h);
    });
    final top = _hudH > 0 ? _hudH : MediaQuery.of(context).padding.top + 210;
    return Offset(screen.width - 50, top + 40);
  }

  void _tapMoon() {
    final day = moonDayAt(farm.now());
    if (farm.moonGiftReady) {
      final c = farm.moonCoins, x = farm.moonXp;
      farm.claimMoon();
      _say('🌕 Trông trăng đêm ${lunarDayName(day)}: +${fmtNum(c)} xu, +$x kinh nghiệm');
      return;
    }
    _say('${moonIcon(day)} Đêm ${lunarDayName(day)} âm lịch: ${moonName(day).toLowerCase()}');
  }

  Widget _hudBar() {
    final need = xpToNext(farm.level);
    final q = farm.currentQuest;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          // level, coins and storage shrink to fit so the menu button never
          // leaves the screen on narrow phones or with big numbers
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
          // level + xp
          Container(
            height: 40,
            padding: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(color: const Color(0xE6FFF8E7), borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD9B97A), width: 1.5)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Color(0xFF1E88E5), shape: BoxShape.circle),
                child: Text('${farm.level}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 64,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                        value: farm.xp / need, minHeight: 7, color: const Color(0xFF42A5F5), backgroundColor: creamDark),
                  ),
                  const SizedBox(height: 2),
                  Text('${farm.xp}/$need', style: const TextStyle(fontSize: 10, color: brownLight, fontWeight: FontWeight.w700)),
                ]),
              ),
            ]),
          ),
          const SizedBox(width: 6),
          _chip(Coin(farm.coins, size: 15, short: true)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: _openStorage,
            child: _chip(Text('📦 ${farm.stored}/${farm.storageCap}',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: farm.stored >= farm.storageCap ? red : brown))),
          ),
              ]),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: _openMenu,
            child: _chip(const Icon(Icons.menu_rounded, color: brown, size: 22)),
          ),
        ]),
        const SizedBox(height: 6),
        // quest on the left, today's date + weather on the right
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Align(alignment: Alignment.centerLeft, child: q == null ? const SizedBox.shrink() : _questChip(q))),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: _openCalendar,
            // ✨ and gold while today's giờ hoàng đạo is on
            child: _badged(
                _chip(
                    Text('${farm.luckyNow ? '✨' : farm.festival?.def.icon ?? skyIcon(farm.weather, farm.now())} ${lunarToday(farm).short}',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: brown)),
                    color: farm.luckyNow ? const Color(0xF0FFE082) : null),
                farm.festReadyCount),
          ),
        ]),
        const SizedBox(height: 6),
        // one slim column on the right: chat, "more", shop, and only the
        // things happening right now (weekly event, trader, truck)
        Align(
          alignment: Alignment.centerRight,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListenableBuilder(
              listenable: ChatService.instance,
              builder: (_, child) => _badged(child!, ChatService.instance.unread, max: 99),
              child: _side('💬', _openChat),
            ),
            _badged(_side('', _openMore, child: const Icon(Icons.apps_rounded, color: brown, size: 22)), _moreBadge, max: 9),
            _side('🛍️', _openPaidShop),
            _badged(_side('📋', _openTodo), farm.todoBadge),
            if (farm.weekOpen) _badged(_side(farm.weekTheme.icon, _openWeek), farm.weekReady),
            // someone at the door, or a story to hear
            if (farm.bondBadge > 0) _badged(_side('👋', _openBond), farm.bondBadge),
            if (farm.traderHere) _badged(_side('⛵', _openTrader), farm.traderReady),
            if (farm.choNoiOpen) _badged(_side('🛶', _openChoNoi), farm.choNoiReady),
            // the truck only while a crate can be loaded; else under Thêm
            if (farm.truckReady > 0) _badged(_side('🚚', _openTruck), farm.truckReady),
          ]),
        ),
      ]),
    );
  }

  int get _moreBadge =>
      farm.memNewCount + farm.achReadyCount + farm.ocopReady + farm.friendsBadge + (farm.level >= FarmRiver.riverLevel && farm.riverCasts > 0 ? 1 : 0) +
      (farm.hoiBadge > 0 ? 1 : 0) + farm.muaVuReady;

  Widget _side(String icon, VoidCallback onTap, {Widget? child}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xE6FFF8E7),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD9B97A), width: 1.5),
            ),
            child: child ?? Text(icon, style: const TextStyle(fontSize: 18)),
          ),
        ),
      );

  /// Everything that used to crowd the HUD, in one small grid.
  void _openMore() {
    SoundService.instance.play('tap');
    _select(null);
    void go(BuildContext c, VoidCallback open) {
      Navigator.pop(c);
      open();
    }

    final river = farm.level >= FarmRiver.riverLevel;
    showFarmSheet(
      context,
      (c) => Column(children: [
        SheetHeader('🏘️ ${villageTitle(farm.projects.length)}'),
        Expanded(
          child: GridView.count(
            crossAxisCount: 4,
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: .95,
            children: [
              _moreTile('📋', 'Việc nhà', () => go(c, _openTodo), badge: farm.todoBadge),
              _moreTile('🗺️', 'Bản đồ', () => go(c, _openMap)),
              _moreTile(farm.friendsOpen ? '👥' : '🔒', farm.friendsOpen ? 'Bạn bè' : 'Bạn bè · cấp ${FarmFriends.openLevel}',
                  () => go(c, _openFriends), badge: farm.friendsBadge),
              _moreTile(farm.level >= farOpenLevel ? '⛵' : '🔒', farm.level >= farOpenLevel ? 'Cù lao' : 'Cù lao · cấp $farOpenLevel',
                  () => go(c, _openFar), badge: farm.farTasksReady),
              _moreTile(farm.level >= farOpenLevel ? '🛶' : '🔒', farm.level >= farOpenLevel ? 'Chợ nổi' : 'Chợ nổi · cấp $farOpenLevel',
                  () => go(c, _openChoNoi), badge: farm.choNoiReady),
              _moreTile(farm.muaVuOpen ? farm.muaVu.icon : '🔒', farm.muaVuOpen ? 'Mùa vụ' : 'Mùa vụ · cấp ${FarmMuaVu.openLevel}',
                  () => go(c, _openMuaVu), badge: farm.muaVuReady),
              _moreTile(farm.truckOpen ? '🚚' : '🔒', farm.truckOpen ? 'Chuyến hàng' : 'Chuyến hàng · cấp ${FarmTruck.truckLevel}',
                  () => go(c, _openTruck), badge: farm.truckReady),
              _moreTile(farm.contestOpen ? farm.contest.icon : '🔒',
                  farm.contestOpen ? 'Hội thi' : 'Hội thi · cấp ${FarmContest.contestLevel}', () => go(c, _openContest)),
              _moreTile(farm.hoiUnlocked ? '🎪' : '🔒', farm.hoiUnlocked ? 'Hội làng' : 'Hội làng · cấp ${FarmHoi.openLevel}',
                  () => go(c, _openHoi), badge: farm.hoiBadge > 0 ? 1 : 0),
              _moreTile(farm.bondOpen ? '❤️' : '🔒', farm.bondOpen ? 'Bà con' : 'Bà con · cấp ${FarmBond.openLevel}',
                  () => go(c, _openBond), badge: farm.bondBadge),
              _moreTile(farm.ocopOpen ? '🎖️' : '🔒', farm.ocopOpen ? 'OCOP' : 'OCOP · cấp ${FarmOcop.openLevel}',
                  () => go(c, _openOcop), badge: farm.ocopReady),
              _moreTile('📖', 'Kỷ niệm', () => go(c, _openAlbum), badge: farm.memNewCount),
              _moreTile('🏅', 'Thành tựu', () => go(c, _openAchievements), badge: farm.achReadyCount),
              _moreTile('🏆', 'Xếp hạng', () => go(c, _openLeaderboard)),
              _moreTile(river ? '🎣' : '🔒', river ? 'Câu cá' : 'Câu cá · cấp ${FarmRiver.riverLevel}',
                  () => go(c, _openRiver), badge: river ? farm.riverCasts : 0),
              _moreTile(skyIcon(farm.weather, farm.now()), 'Thời tiết', () => go(c, () => showWeather(context, farm))),
              _moreTile('📅', 'Lịch âm', () => go(c, _openCalendar), badge: farm.festReadyCount),
              _moreTile('🛍️', 'Cửa hàng', () => go(c, _openPaidShop)),
            ],
          ),
        ),
      ]),
      height: .52,
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  Widget _moreTile(String icon, String label, VoidCallback onTap, {int badge = 0}) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E7),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD9B97A), width: 1.5),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            _badged(Text(icon, style: const TextStyle(fontSize: 26)), badge),
            const SizedBox(height: 4),
            Text(label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: brown)),
          ]),
        ),
      );

  // once per festival per session: tell the player it has begun
  String _festSaid = '';
  void _festivalNotice() {
    final f = farm.activeFestival;
    if (f == null || f.key == _festSaid || farm.tutStep != null) return;
    if (kIsWeb && Uri.base.queryParameters['shot'] != null) return; // clean store screenshots
    _festSaid = f.key;
    _say('${f.def.icon} ${f.def.name} đã đến! Mở lịch 📅 để xem đơn hàng lễ hội');
  }

  // a memory opened while playing: show its card once nothing else is up
  bool _memShowing = false;
  void _memoryCard() {
    if (_memShowing || farm.memFresh.isEmpty || _levelUps.isNotEmpty || farm.tutStep != null) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final m = memoryById(farm.memFresh.removeAt(0));
    if (m == null) return;
    _memShowing = true;
    SoundService.instance.play('quest');
    showMemory(context, farm, m, _report, fresh: true).whenComplete(() {
      _memShowing = false;
      if (mounted) setState(() {});
    });
  }

  void _openAlbum() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => AlbumSheet(farm, _report), height: .86).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openCalendar() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => CalendarSheet(farm, _report), height: .86).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openAchievements() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => AchievementsSheet(farm, _report), height: .82).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _skipTutorial() {
    farm.tutFinish();
    setState(() {});
    _maybeLoginGift();
  }

  void _finishTutorial() {
    SoundService.instance.play('quest');
    farm.tutFinish();
    setState(() {});
    _maybeLoginGift();
  }

  Widget _badged(Widget child, int n, {int max = 0}) => Stack(clipBehavior: Clip.none, children: [
        child,
        if (n > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: red, borderRadius: BorderRadius.circular(10)),
              child: Text(max > 0 && n > max ? '$max+' : '$n', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
            ),
          ),
      ]);

  void _openLeaderboard() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => LeaderboardSheet(farm), height: .8);
  }

  /// A purchase went through (or failed): say so.
  void _onPurchaseMessage() {
    final m = PurchaseService.instance.message.value;
    if (m == null || !mounted) return;
    PurchaseService.instance.message.value = null;
    if (m.contains('\n') || m.startsWith('🎁')) {
      SoundService.instance.play('quest');
      // bought while signed out: what was bought lives only on this phone,
      // so offer the Google sign-in right here (Play review, 2026-12-06:
      // a player who bought every pack feared losing it all)
      final cs = CloudSave.instance;
      final askSignIn = cs.available && cs.user == null;
      showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: cream,
          title: const Text('Cảm ơn bà con!', textAlign: TextAlign.center, style: TextStyle(color: brown, fontWeight: FontWeight.w900)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m, style: const TextStyle(color: brown, height: 1.4)),
              if (askSignIn)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                      '🔐 Bạn chưa đăng nhập. Đăng nhập bằng tài khoản Google (Gmail)${CloudSave.instance.isApplePlatform ? ' hoặc Apple' : ''} '
                      'để giữ nông trại và hàng đã mua: cài lại game hay đổi điện thoại, đăng nhập lại là có ngay.',
                      style: const TextStyle(color: red, fontSize: 13, height: 1.35, fontWeight: FontWeight.w700)),
                ),
            ]),
          ),
          actions: [
            Center(
              child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 6, children: [
                if (askSignIn)
                  PillButton('Đăng nhập',
                      leading: cs.isApplePlatform ? null : const Text('G', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                      onTap: () async {
                        Navigator.pop(c);
                        await signInPick(context);
                      }),
                PillButton(askSignIn ? 'Để sau' : 'Tuyệt vời!',
                    color: askSignIn ? brownLight : green, onTap: () => Navigator.pop(c)),
              ]),
            ),
          ],
        ),
      );
    } else {
      _say(m, error: m.startsWith('Giao dịch lỗi') || m.startsWith('Giao dịch không') || m.startsWith('Không'));
    }
    setState(() {});
  }

  void _openWeek() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => WeekSheet(farm, _report), height: .86).then((_) {
      if (mounted) setState(() {});
    });
  }

  // once per visit: the trader's boat has tied up
  int _traderSaid = 0;
  void _traderNotice() {
    if (!farm.traderHere || farm.traderVisitNow == _traderSaid || farm.tutStep != null) return;
    if (kIsWeb && Uri.base.queryParameters['shot'] != null) return;
    _traderSaid = farm.traderVisitNow;
    _say('⛵ Thương lái đã cập bến! Chạm vào ghe để bán hàng giá cao');
  }

  void _openTruck() {
    if (!farm.truckOpen) {
      _report('Chuyến hàng lên phố mở ở cấp ${FarmTruck.truckLevel}');
      return;
    }
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => TruckSheet(farm, _report), height: .82).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openBond() {
    if (!farm.bondOpen) {
      _report('Tình làng nghĩa xóm mở ở cấp ${FarmBond.openLevel}');
      return;
    }
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => BondSheet(farm, _report), height: .86).then((_) {
      if (mounted) setState(() {});
    });
  }

  /// Việc nhà: a line picked there crosses the river if need be, then
  /// flies the camera to that place and selects it.
  Future<void> _openTodo() async {
    SoundService.instance.play('tap');
    _select(null);
    final o = await showFarmSheet<Obj>(context, (_) => TodoSheet(farm), height: .8);
    if (o == null || !mounted) return;
    if (FarmFar.isFar(o.y) != (farm.land == 1)) {
      if (!farm.farOpen) return;
      await _cross();
      if (!mounted) return;
    }
    _focusOn(o);
  }

  void _focusOn(Obj o) {
    final scale = _tc.value.getMaxScaleOnAxis();
    final p = _view.iso.p(o.x + o.w / 2, o.y + o.h / 2);
    _tc.value = Matrix4.identity()
      ..translateByDouble(_screen.width / 2 - p.dx * scale, _screen.height * .4 - p.dy * scale, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
    _select(o);
  }

  void _openFriends() {
    if (!farm.friendsOpen) {
      _report('Bạn bè mở ở cấp ${FarmFriends.openLevel}');
      return;
    }
    SoundService.instance.play('tap');
    _select(null);
    // ?sheet=friends on web demos shows the sheet as if signed in
    final online = Neighbors.instance.available || (kIsWeb && Uri.base.queryParameters['sheet'] == 'friends');
    showFarmSheet(context, (_) => FriendsSheet(farm, _report, online: online), height: .86).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openOcop() {
    if (!farm.ocopOpen) {
      _report('Nông sản OCOP mở ở cấp ${FarmOcop.openLevel}');
      return;
    }
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => OcopSheet(farm, _report), height: .86).then((_) {
      if (mounted) setState(() {});
    });
  }

  // a heart or an OCOP star just earned, and once a day: someone at the door
  int _callerSaid = 0;
  void _bondNotice() {
    if (_toast != null || farm.tutStep != null) return;
    final fresh = farm.bondFresh.isNotEmpty ? farm.bondFresh : farm.ocopFresh;
    if (fresh.isNotEmpty) {
      if (farm.bondFresh.isNotEmpty) {
        farm.bondFresh = '';
      } else {
        farm.ocopFresh = '';
      }
      SoundService.instance.play('quest');
      _say(fresh);
      return;
    }
    if (kIsWeb && Uri.base.queryParameters['shot'] != null) return;
    final d = Farm.dayKey(farm.now());
    if (d == _callerSaid) return;
    final c = farm.caller;
    if (c == null) return;
    _callerSaid = d;
    _say('👋 ${c.v.name} ghé nhà chơi! Chạm 👋 để ra đón');
  }

  void _openHoi() {
    if (!farm.hoiUnlocked) {
      _report('Hội làng mở ở cấp ${FarmHoi.openLevel}');
      return;
    }
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => HoiSheet(farm, _report), height: .86).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openContest() {
    if (!farm.contestOpen) {
      _report('Hội thi nông sản mở ở cấp ${FarmContest.contestLevel}');
      return;
    }
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => ContestSheet(farm, _report), height: .86).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _catchKite() {
    final msg = farm.catchKite();
    if (msg != null) _say(msg);
  }

  // once per day: today's giờ hoàng đạo has begun
  int _luckySaid = 0;
  void _luckyNotice() {
    if (!farm.luckyNow || farm.tutStep != null) return;
    final d = Farm.dayKey(farm.now());
    if (d == _luckySaid || _toast != null) return;
    if (kIsWeb && Uri.base.queryParameters['shot'] != null) return;
    _luckySaid = d;
    _say('✨ Giờ hoàng đạo (${farm.luckyToday}): gieo trồng nhanh hơn ${(FarmLuck.luckySpeed * 100).round()}%, hàng dự thi to hơn!');
  }

  void _openTrader() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => TraderSheet(farm, _report), height: .72).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openMuaVu() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => MuaVuSheet(farm, _report), height: .8).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openChoNoi() {
    if (farm.level < farOpenLevel) {
      _report('Chợ nổi ở cù lao, mở từ cấp $farOpenLevel');
      return;
    }
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => ChoNoiSheet(farm, _report), height: .78).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _invite(BuildContext origin) {
    final name = farm.name.isEmpty ? '' : ' Nông trại của mình tên là "${farm.name}".';
    ShareService.instance.share(
      kind: 'invite',
      origin: origin,
      headline: farm.name.isEmpty ? 'Về quê làm ruộng cùng mình!' : 'Nông trại ${farm.name}',
      detail: 'Cấp ${farm.level} · ${fmtNum(farm.coins)} xu',
      text: 'Về quê làm ruộng cùng mình trong Mùa Lúa Chín 🌾 Trồng lúa, nuôi gà vịt, câu cá, '
          'đón Tết làng và thăm nông trại hàng xóm.$name',
    );
  }

  void _openRiver() {
    if (farm.level < FarmRiver.riverLevel) {
      _report('Câu cá ngoài sông mở ở cấp ${FarmRiver.riverLevel}');
      return;
    }
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => RiverSheet(farm, _report), height: .8).then((_) {
      if (mounted) setState(() {});
    });
  }

  /// Thu hết / Gieo lại: one tap for everything ripe, one to sow, stock
  /// and feed again what was there before.
  Widget _doAllRow() {
    final ripe = farm.readyCount, redo = farm.redoCount;
    if (ripe == 0 && redo == 0 && !farm.farOpen && !farm.tidyOffer) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 6, children: [
        if (farm.tidyOffer) PillButton('📦 Kho đầy', color: red, onTap: _barnFull),
        if (farm.farOpen) _ferryPill(),
        if (redo > 0)
          PillButton('🌱 Gieo lại ($redo)', color: const Color(0xFF6D9B2F), onTap: () {
            final (sown, stocked, fed, err) = farm.redoAll();
            final parts = [
              if (sown > 0) 'gieo $sown ô',
              if (stocked > 0) 'thả $stocked ao',
              if (fed > 0) 'cho ăn $fed chuồng',
            ];
            if (parts.isEmpty) {
              _report(err ?? 'Chưa có gì để gieo lại');
            } else {
              _say('Đã ${parts.join(', ')}${err != null ? ' · $err' : ''}', error: err != null);
            }
          }),
        if (ripe > 0)
          PillButton('🧺 Thu hết ($ripe)', color: gold, onTap: () {
            final (n, err) = farm.harvestAll();
            if (err != null && err.startsWith('Kho đầy') && farm.tidyOffer) unawaited(_barnFull());
            if (n == 0) {
              _report(err);
            } else {
              _say('Đã thu $n chỗ${err != null ? ' · $err' : ''}', error: err != null);
            }
          }),
        ]),
      ),
    );
  }

  Future<void> _tidy() async {
    final said = await showTidyDialog(context, farm);
    if (said != null && mounted) _say(said);
  }

  /// The barn is full: bigger storage first (Bảng Giàu có counts what is
  /// kept), Dọn kho second.
  Future<void> _barnFull() async {
    final pick = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: cream,
        title: const Text('📦 Kho sắp đầy', style: TextStyle(fontWeight: FontWeight.w900, color: brown)),
        content: Text(
          'Kho đang chứa ${fmtNum(farm.stored)}/${fmtNum(farm.storageCap)}, '
          'giá trị 💰 ${fmtNum(farm.wealth)} xu.\n\n'
          'Mở rộng kho để giữ hàng: Bảng Giàu có xếp hạng theo giá trị kho, hàng càng nhiều càng giàu. '
          'Nâng cấp nhà kho bằng xu, hoặc xây Hầm chứa, Vựa lúa trong cửa hàng.',
          style: const TextStyle(color: brown, fontSize: 13.5, height: 1.35),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, 'tidy'), child: const Text('🧹 Dọn kho')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: () => Navigator.pop(d, 'shop'),
            child: const Text('🛍️ Mở rộng kho', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (pick == 'shop') _openPaidShop();
    if (pick == 'tidy') await _tidy();
  }

  /// Crosses the river; counts what is ripe over there, and the errands
  /// whose reward waits.
  Widget _ferryPill() {
    final n = farm.otherReady + farm.farTasksReady;
    return PillButton('${farm.land == 1 ? '🏡 Về nhà' : '⛵ Sang sông'}${n > 0 ? ' ($n)' : ''}',
        color: const Color(0xFF2F7FB5), onTap: farm.farTasksReady > 0 ? _openFar : _cross);
  }

  void _openPaidShop() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => PaidShopSheet(farm), height: .85);
  }

  void _openChat() {
    SoundService.instance.play('tap');
    _select(null);
    showChatSheet(context, farm);
  }

  static List<ChatMsg> _demoChat() {
    final t = DateTime.now().millisecondsSinceEpoch;
    var i = 0;
    ChatMsg m(String name, int lv, String text, [ChatMsg? to]) =>
        ChatMsg(id: 'd${i++}', uid: name, name: name, level: lv, text: text, at: t - (12 - i) * 240000,
            av: avatars[name.length * 7 % avatars.length], re: to == null ? null : ChatReply.of(to));
    final ask = m('Trại Gà Út Hiền', 22, 'Ai có lá dâu dư bán em với ạ');
    return [
      m('Vườn Bác Tư', 38, 'Chào bà con, sáng nay trời nắng đẹp phơi thóc được rồi!'),
      ask,
      m('Nông trại Hai Lúa', 44, 'Lên chợ phiên mình đang bày 20 kén tằm nè'),
      m('Ruộng Nhà Ngoại', 31, 'Út Hiền ơi chiều mình bày 30 lá dâu lên chợ nha', ask),
      m('Ruộng Nhà Ngoại', 31, 'Nếp cẩm trồng lâu mà làm sữa chua bán được giá ghê'),
      m('Vườn Bác Tư', 38, 'Ghé làng mình thu hoạch hộ nha, cảm ơn cả nhà 🌾'),
    ];
  }

  void _claimQuest() {
    final q = farm.currentQuest;
    if (q == null || !farm.questDone) return;
    farm.claimQuest();
    _say('Nhận ${q.coins} xu thưởng nhiệm vụ!');
  }

  void _openQuests() {
    SoundService.instance.play('tap');
    _select(null);
    showFarmSheet(context, (_) => QuestSheet(farm, _claimQuest), height: .75);
  }

  Widget _questChip(QuestDef q) => GestureDetector(
            onTap: farm.questDone ? _claimQuest : _openQuests,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 330),
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
              decoration: BoxDecoration(
                color: farm.questDone ? const Color(0xF0FFE082) : const Color(0xE6FFF8E7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: farm.questDone ? gold : const Color(0xFFD9B97A), width: 1.5),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('📜', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(q.text,
                      style: const TextStyle(fontWeight: FontWeight.w800, color: brown, fontSize: 13)),
                ),
                const SizedBox(width: 8),
                if (farm.questDone)
                  const Text('Nhận 🎁', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFD84315)))
                else
                  Text('${math.min(farm.questValue(q), q.target)}/${q.target}',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: greenDark)),
              ]),
            ),
          );

  Widget _chip(Widget child, {bool small = false, Color? color}) => Container(
        height: small ? 26 : 40,
        padding: EdgeInsets.symmetric(horizontal: small ? 8 : 12),
        decoration: BoxDecoration(
          color: color ?? const Color(0xE6FFF8E7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color != null ? gold : const Color(0xFFD9B97A), width: 1.5),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [child]),
      );

  Widget _modeBanner(String label, VoidCallback close) => Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
        padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
        decoration: BoxDecoration(color: const Color(0xEE3F7A1C), borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
          IconButton(onPressed: close, icon: const Icon(Icons.close_rounded, color: Colors.white)),
        ]),
      );

  Widget _bottomBar() {
    final deliverable = farm.orders.where(farm.canDeliver).length + farm.festReadyCount +
        farm.daily.where((o) => o.waitUntil >= 0 && o.need.entries.every((e) => farm.countOf(e.key) >= e.value)).length;
    final tut = farm.tutStep;
    Widget btn(String icon, String label, VoidCallback onTap, {int badge = 0, bool hint = false}) => Expanded(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                  if (hint)
                    Container(
                      width: 42,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE082),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE65100), width: 2),
                      ),
                    ),
                  Text(icon, style: const TextStyle(fontSize: 26)),
                  if (badge > 0)
                    Positioned(
                      right: -10,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(color: red, borderRadius: BorderRadius.circular(10)),
                        child: Text('$badge',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
                      ),
                    ),
                ]),
                Text(label,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: brown)),
              ]),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      decoration: cardDeco(),
      child: Row(children: [
        btn('🏗️', 'Xây dựng', _openShop, hint: tut == Tut.build),
        btn('📦', 'Kho & Chợ', _openStorage),
        btn('📋', 'Đơn hàng', _openOrders, badge: deliverable, hint: tut == Tut.order),
        btn('🏛️', 'Nông thôn mới', _openProjects),
      ]),
    );
  }

  Widget _placeBar() {
    final type = _placeType ?? _moving!.type;
    final d = bdef(type);
    final turnable = Farm.canFlip(type);
    final ok = farm.canPlace(type, _view.ghostX, _view.ghostY, ignore: _moving?.id, flip: _view.ghostFlip && turnable);
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: cardDeco(),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_moving != null ? 'Di chuyển ${d.name}' : d.name,
                style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15)),
            Text(ok
                    ? 'Chạm bản đồ để chọn chỗ khác'
                    : FarmFar.isRaft(type)
                        ? 'Bè cá chỉ thả trên con rạch, ở mảnh đất đã mua'
                        : 'Chỗ này không đặt được — chạm chỗ khác',
                style: TextStyle(fontSize: 12, color: ok ? brownLight : red)),
            if (_placeType != null) Coin(farm.buildCost(type), size: 12.5),
          ]),
        ),
        if (turnable)
          IconButton(
            tooltip: 'Xoay',
            visualDensity: VisualDensity.compact,
            onPressed: _turnGhost,
            icon: const Icon(Icons.flip_rounded, color: brownLight),
          ),
        PillButton('Hủy', color: brownLight, onTap: _cancelPlace),
        const SizedBox(width: 8),
        PillButton(_moving != null ? 'Đặt' : 'Xây', onTap: ok ? _confirmPlace : null),
      ]),
    );
  }
}
