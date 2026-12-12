// ignore_for_file: avoid_print
// Turns AI-generated art in art_src/ into game sprites in assets/sprites/.
//
//   dart run tool/sprites.dart            (all files)
//   dart run tool/sprites.dart nha_0 ga   (only these)
//
// For each art_src/<key>.(png|jpg|jpeg|webp):
//  1. background removal — kept as-is if the image already has real
//     transparency; otherwise the plain background (white, a flat colour or
//     a fake grey/white checkerboard) is flood-filled away from the borders,
//     with a soft edge so outlines do not look cut out;
//  2. trimmed to the visible object;
//  3. scaled down to its on-map size (see maxWidthFor) and written as PNG.
// Then it lists which expected sprites are still missing (see art/PROMPTS.md).
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

final expected = [
  // plots + crops (stage 1 seedling, 2 growing, 3 ripe)
  'ruong', 'luong',
  for (final c in ['lua', 'nep', 'rau', 'ngo', 'khoai', 'lac', 'dau', 'mia', 'ot', 'dua', 'cuc', 'dautuong', 'che', 'tam', 'nghe', 'dau_tam', 'coi', 'nep_cam'])
    for (final s in [1, 2, 3]) '${c}_$s',
  // trees (+ _qua = with ripe fruit)
  for (final t in ['cay_chuoi', 'cay_xoai', 'cay_dua', 'cay_buoi', 'cay_vai', 'cay_nhan', 'cay_hong', 'cay_cam', 'cay_mit', 'cay_cau']) ...[t, '${t}_qua'],
  // animals + pens
  'ga', 'vit', 'lon', 'trau', 'bo', 'de',
  'chuong_ga', 'chuong_vit', 'chuong_lon', 'chuong_trau', 'chuong_bo', 'chuong_de', 'vuon_ong', 'nha_tam',
  'ao', 'may_xay', 'lo_banh', 'xuong_mia', 'xuong_ca', 'xuong_dau', 'xuong_che', 'khung_cui', 'xuong_mut',
  'nha_0', 'nha_1', 'nha_2', 'nha_3', 'nha_4', 'nha_5',
  'nha_kho_0', 'nha_kho_1', 'nha_kho_2', 'nha_kho_3', 'nha_kho_4',
  'gieng', 'cong_lang', 'tram_bom', 'tram_dien', 'truong', 'tram_y_te', 'cho_que', 'nha_van_hoa', 'dinh_lang',
  'rom_dong', 'chum', 'bu_nhin', 'cho', 'hoa_dao', 'tre', 'cay_da',
  'bui', 'da', 'goc_cay',
];

/// Ground art (batch 8), all optional.
const ground = {'co_hoa', 'ho_sen', 'sen_1', 'sen_2', 'lau', 'cau_go', 'cau_be_tong', 'cay_xa_1', 'cay_xa_2', 'cay_xa_3'};

/// Optional pose sprites (eating / lying down); not counted as missing.
final optional = [
  for (final a in ['ga', 'vit', 'lon', 'trau', 'bo', 'de']) ...['${a}_an', '${a}_nam'],
  'cho_thuc', 'cho_ngu',
  // batch 13: villagers
  'nguoi_ganh', 'nguoi_xe_dap', 'nguoi_chan_vit', 'be_thoi_sao', 'nguoi_cay_lua', 'nguoi_cuoc_dat', 'tre_tha_dieu', 'tre_chay', 'thuyen_cheo',
  // batch 14 + 19: paid buildings
  'ham_chua', 'vua_lua',
  // batch 18: second wave of village projects
  'tram_nuoc', 'khuyen_nong', 'htx', 'san_bong', 'buu_dien',
  // batch 9: drying yard states and festival gifts
  'san_phoi', 'san_phoi_thoc', 'san_phoi_bat', 'san_phoi_kho',
  'cay_neu', 'den_long', 'cay_du', 'gio_qua', 'chau_sen', 'den_ong_sao', 'coi_gia',
  // batch 15: decorations and weekly event gifts (1.8.0)
  'hang_rao', 'duong_gach', 'chong_tre', 'cong_ngo', 'gian_hoa', 'cot_den', 'ao_sen', 'cay_mai', 'hon_non_bo',
  'bo_lua', 'o_ga', 'gian_bau', 'thuyen_nan', 'binh_gom', 'xe_bo',
  // batch 22: the cù lao
  'ben_do', 'cau_khi', 'dua_nuoc', 'lo_keo', 'nha_kho_5', 'nha_kho_6', 'nha_kho_7',
  for (final c in ['hoasen']) for (final s in [1, 2, 3]) '${c}_$s',
  for (final t in ['cay_chomchom', 'cay_thanhlong']) ...[t, '${t}_qua'],
  // batch 25: the cù lao, bản B
  'be_ca', 'bep_mv',
  for (final t in ['cay_mangcut', 'cay_saurieng']) ...[t, '${t}_qua'],
  // batch 26: third wave of village projects (1.19)
  'cau_culao', 'kho_lanh', 'thu_gom_rac', 'du_lich', 'tram_khi_tuong', 'thu_vien',
  // batch 27: Gác bếp (1.19)
  'gac_bep',
  // batch 28: folk-tale avatars (1.19)
  'av_chu_cuoi', 'av_thach_sanh', 'av_co_tam', 'av_thanh_giong', 'av_be_chan_trau', 'av_mai_an_tiem',
  // batch 30: chợ nổi and mùa vụ gifts (1.19)
  'beo_cho_noi', 'xuong_ba_la', 'khap_nuoc', 'den_hoa_dang', 'guong_nuoc', 'co_hoi', 'den_keo_quan', 'trong_hoi',
];

/// Max width by on-map size: about 3x the largest zoom on a 3x phone.
int maxWidthFor(String key) {
  const animals = {'ga', 'vit', 'lon', 'trau', 'bo', 'de'};
  const big = {'cho_que', 'dinh_lang', 'truong', 'nha_van_hoa', 'htx', 'san_bong', 'du_lich'};
  if (animals.contains(key) || animals.any((a) => key == '${a}_an' || key == '${a}_nam')) return 160;
  if (key.startsWith('nguoi_') || key.startsWith('tre_') || key == 'be_thoi_sao') return 160; // villagers walking about
  if (key == 'thuyen_cheo') return 256; // the river sampan with its boatman
  if (key.startsWith('nv_')) return 256; // villagers' portraits (Bà con)
  if (key.startsWith('av_')) return 256; // folk-tale avatars
  if (key.startsWith('item_') || key == 'cho_thuc' || key == 'cho_ngu') return 128;
  if (key == 'ho_sen') return 768; // one picture for the whole lake
  if (key.startsWith('cau_') || key.startsWith('san_phoi') || key == 'cay_du') return 400;
  if (key == 'nha_tam' || key == 'ham_chua' || key == 'ao_sen' || key == 'xe_bo') return 400;
  if (const {'lo_keo', 'bep_mv', 'be_ca', 'ben_do', 'vua_lua', 'tram_nuoc', 'khuyen_nong', 'buu_dien',
      'kho_lanh', 'thu_gom_rac', 'thu_vien'}.contains(key)) {
    return 400;
  }
  if (key == 'tram_khi_tuong') return 256;
  if (key.startsWith('nha_') || big.contains(key)) return 512;
  if (key.startsWith('nha_kho')) return 400;
  if (key.startsWith('chuong_') || const {'ao', 'may_xay', 'lo_banh', 'xuong_mia', 'xuong_ca',
      'tram_bom', 'tram_y_te', 'cong_lang', 'cay_da', 'vuon_ong', 'xuong_dau', 'xuong_che', 'nha_tam', 'khung_cui', 'xuong_mut', 'gac_bep'}.contains(key)) {
    return 400;
  }
  return 256;
}
const tol = 46.0;

void main(List<String> args) {
  final src = Directory('art_src');
  final out = Directory('assets/sprites')..createSync(recursive: true);
  if (!src.existsSync()) {
    stderr.writeln('art_src/ not found');
    exit(1);
  }
  final files = src.listSync().whereType<File>().where((f) {
    final n = f.uri.pathSegments.last.toLowerCase();
    return RegExp(r'\.(png|jpe?g|webp)$').hasMatch(n);
  }).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final key = name.substring(0, name.lastIndexOf('.')).toLowerCase();
    if (args.isNotEmpty && !args.contains(key)) continue;
    if (key == 'guong_nuoc' || key == 'den_keo_quan') {
      print('-- $key: dùng tool/${key == 'guong_nuoc' ? 'water_wheel' : 'lantern'}.dart (tách lớp để chuyển động)');
      continue;
    }
    final decoded = img.decodeImage(f.readAsBytesSync());
    if (decoded == null) {
      print('!! $name: cannot decode');
      continue;
    }
    // memory paintings (batch 10): whole pictures, kept with their
    // background, as jpg in assets/memories/<id>.jpg
    if (key.startsWith('ky_uc_')) {
      var pic = decoded.convert(numChannels: 3, format: img.Format.uint8);
      if (pic.width > 900) pic = img.copyResize(pic, width: 900, interpolation: img.Interpolation.cubic);
      final dir = Directory('assets/memories')..createSync(recursive: true);
      File('${dir.path}/${key.substring(6)}.jpg').writeAsBytesSync(img.encodeJpg(pic, quality: 84));
      print('ok $key  ${pic.width}x${pic.height}  tranh ký ức');
      continue;
    }
    // folk-tale avatars (batch 28): square pictures with their own
    // background, shown cropped to a circle: centre-cropped, no removal
    if (key.startsWith('av_')) {
      final side = math.min(decoded.width, decoded.height);
      var sq = img.copyCrop(decoded, x: (decoded.width - side) ~/ 2, y: (decoded.height - side) ~/ 2, width: side, height: side);
      sq = img.copyResize(sq, width: 256, height: 256, interpolation: img.Interpolation.cubic);
      File('${out.path}/$key.png').writeAsBytesSync(img.encodePng(sq.convert(numChannels: 3), level: 9));
      print('ok $key  256x256  ảnh đại diện vuông');
      continue;
    }
    var im = decoded.convert(numChannels: 4, format: img.Format.uint8);
    final hadAlpha = _transparentShare(im) > .03;
    if (!hadAlpha) _removeBackground(im);
    im = _trim(im);
    final maxWidth = maxWidthFor(key);
    if (im.width > maxWidth) {
      im = img.copyResize(im, width: maxWidth, interpolation: img.Interpolation.cubic);
    }
    File('${out.path}/$key.png').writeAsBytesSync(img.encodePng(im, level: 9));
    final note = expected.contains(key) || optional.contains(key) || key.startsWith('item_') || key.startsWith('nv_') || key.startsWith('dat_') || ground.contains(key) ? '' : '   (tên lạ — kiểm tra lại tên file?)';
    print('ok $key  ${im.width}x${im.height}  ${hadAlpha ? 'nền trong suốt sẵn' : 'đã xóa nền'}$note');
  }
  final have = out.listSync().map((e) => e.uri.pathSegments.last).where((n) => n.endsWith('.png')).map((n) => n.substring(0, n.length - 4)).toSet();
  final missing = expected.where((k) => !have.contains(k)).toList();
  print('\n${expected.length - missing.length}/${expected.length} sprites. Còn thiếu: ${missing.isEmpty ? 'không' : missing.join(', ')}');
}

double _transparentShare(img.Image im) {
  var n = 0;
  for (final p in im) {
    if (p.a < 20) n++;
  }
  return n / (im.width * im.height);
}

double _dist(num r, num g, num b, List<int> c) {
  final dr = r - c[0], dg = g - c[1], db = b - c[2];
  return math.sqrt(dr * dr + dg * dg + db * db);
}

void _removeBackground(img.Image im) {
  final w = im.width, h = im.height;
  // Dominant colours along the border (a checkerboard gives two).
  final buckets = <int, List<int>>{}; // key -> [count, rSum, gSum, bSum]
  var border = 0;
  void sample(int x, int y) {
    final p = im.getPixel(x, y);
    final k = (p.r.toInt() >> 4) << 8 | (p.g.toInt() >> 4) << 4 | (p.b.toInt() >> 4);
    final b = buckets.putIfAbsent(k, () => [0, 0, 0, 0]);
    b[0]++;
    b[1] += p.r.toInt();
    b[2] += p.g.toInt();
    b[3] += p.b.toInt();
    border++;
  }

  for (var x = 0; x < w; x++) {
    sample(x, 0);
    sample(x, h - 1);
  }
  for (var y = 0; y < h; y++) {
    sample(0, y);
    sample(w - 1, y);
  }
  final bg = [
    for (final b in buckets.values)
      if (b[0] >= border * .04) [b[1] ~/ b[0], b[2] ~/ b[0], b[3] ~/ b[0]],
  ];
  if (bg.isEmpty) return;
  double minD(int x, int y) {
    final p = im.getPixel(x, y);
    var d = double.infinity;
    for (final c in bg) {
      d = math.min(d, _dist(p.r, p.g, p.b, c));
    }
    return d;
  }

  final gone = List<bool>.filled(w * h, false);
  final queue = <int>[];
  void push(int x, int y) {
    final i = y * w + x;
    if (gone[i] || minD(x, y) > tol) return;
    gone[i] = true;
    queue.add(i);
  }

  for (var x = 0; x < w; x++) {
    push(x, 0);
    push(x, h - 1);
  }
  for (var y = 0; y < h; y++) {
    push(0, y);
    push(w - 1, y);
  }
  while (queue.isNotEmpty) {
    final i = queue.removeLast();
    final x = i % w, y = i ~/ w;
    if (x > 0) push(x - 1, y);
    if (x < w - 1) push(x + 1, y);
    if (y > 0) push(x, y - 1);
    if (y < h - 1) push(x, y + 1);
  }
  // Soft edge: pixels touching the background fade by how close they are
  // to the background colour.
  final edge = <int, int>{};
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      if (gone[i]) continue;
      final touches = (x > 0 && gone[i - 1]) || (x < w - 1 && gone[i + 1]) ||
          (y > 0 && gone[i - w]) || (y < h - 1 && gone[i + w]);
      if (!touches) continue;
      final d = minD(x, y);
      if (d < tol * 2.2) edge[i] = (255 * ((d - tol) / (tol * 1.2)).clamp(.15, 1.0)).round();
    }
  }
  for (var i = 0; i < w * h; i++) {
    if (gone[i]) im.getPixel(i % w, i ~/ w).a = 0;
  }
  edge.forEach((i, a) => im.getPixel(i % w, i ~/ w).a = a);
}

img.Image _trim(img.Image im) {
  var x0 = im.width, y0 = im.height, x1 = -1, y1 = -1;
  for (final p in im) {
    if (p.a > 10) {
      x0 = math.min(x0, p.x);
      y0 = math.min(y0, p.y);
      x1 = math.max(x1, p.x);
      y1 = math.max(y1, p.y);
    }
  }
  if (x1 < 0) return im;
  x0 = math.max(0, x0 - 2);
  y0 = math.max(0, y0 - 2);
  x1 = math.min(im.width - 1, x1 + 2);
  y1 = math.min(im.height - 1, y1 + 2);
  return img.copyCrop(im, x: x0, y: y0, width: x1 - x0 + 1, height: y1 - y0 + 1);
}
