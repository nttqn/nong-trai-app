// Ảnh đại diện: the player picks one of these ready-made pictures (no
// uploads: nothing to moderate). The id travels in the save (`av`), the
// leaderboard row, the public village and chat messages; anything not in
// [avatars] (an older or modded game) shows as the default.

/// Ids, each the name of `assets/sprites/{id}.png`.
const avatars = [
  // Bà con (bond.dart portraits)
  'nv_be_na', 'nv_co_hoa', 'nv_co_lan', 'nv_chi_ba', 'nv_anh_hai', 'nv_chu_bay',
  'nv_chu_tam', 'nv_thay_minh', 'nv_ba_tu', 'nv_bac_nam', 'nv_ong_sau', 'nv_truong_thon',
  // animals and the scarecrow
  'trau', 'bo', 'de', 'lon', 'ga', 'vit', 'cho_thuc', 'bu_nhin',
  // produce
  'item_thoc', 'item_xoai', 'item_thanhlong', 'item_cachep',
  // 1.19: Vietnamese folk-tale characters, our own drawings (art đợt 28);
  // the picker shows each only once its picture is in the game
  'av_chu_cuoi', 'av_thach_sanh', 'av_co_tam', 'av_thanh_giong', 'av_be_chan_trau', 'av_mai_an_tiem',
];

/// Folk-tale pictures: square busts, shown cropped to the circle.
bool avatarIsFolk(String id) => id.startsWith('av_');

/// Khung ảnh (1.19, Hội làng): earned by the folk-game titles, three tiers
/// each. Sent after the picture as 'picture|frame' (both short, so 'av'
/// stays within its 20 characters and needs no new field); games older than
/// 1.19 do not know the form and show the default picture.
class FrameDef {
  final String id, name, icon;
  final int tier;
  const FrameDef(this.id, this.name, this.icon, this.tier);
}

const _frameFamilies = {
  'nhayday': ('nd', '🪢', 'Nhảy dây'), 'oanquan': ('oq', '🪨', 'Ô ăn quan'), 'oantuti': ('tt', '✊', 'Oẳn tù tì'),
  'damcuoi': ('dc', '💒', 'đám cưới'),
};
const frameTierNames = ['', 'đồng', 'bạc', 'vàng'];

/// The frame for reaching [tier] (1..3) of achievement [ach].
String frameId(String ach, int tier) => '${_frameFamilies[ach]!.$1}$tier';

final frames = <String, FrameDef>{
  for (final e in _frameFamilies.entries)
    for (var t = 1; t <= 3; t++)
      '${e.value.$1}$t': FrameDef('${e.value.$1}$t', 'Khung ${e.value.$3} ${frameTierNames[t]}', e.value.$2, t),
};

/// [id] if it is one of [avatars] (with a frame from [frames] after '|', if
/// any), else '' (or just '|frame').
String avatarOf(Object? id) {
  if (id is! String) return '';
  final bar = id.indexOf('|');
  final base = bar < 0 ? id : id.substring(0, bar);
  final fr = bar < 0 ? '' : id.substring(bar + 1);
  final b = avatars.contains(base) ? base : '';
  return frames.containsKey(fr) ? '$b|$fr' : b;
}

/// The picture part of an [avatarOf] id.
String avatarBase(String id) {
  final bar = id.indexOf('|');
  return bar < 0 ? id : id.substring(0, bar);
}

/// The frame part of an [avatarOf] id, '' for none.
String avatarFrame(String id) {
  final bar = id.indexOf('|');
  return bar < 0 ? '' : id.substring(bar + 1);
}

String avatarWithFrame(String avatar, String frame) => frame.isEmpty ? avatar : '$avatar|$frame';

String avatarAsset(String id) => 'assets/sprites/$id.png';

/// Portraits are cropped to the face; animals and produce are shown whole.
bool avatarIsPortrait(String id) => id.startsWith('nv_');
