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
];

/// [id] if it is one of [avatars], else ''.
String avatarOf(Object? id) => id is String && avatars.contains(id) ? id : '';

String avatarAsset(String id) => 'assets/sprites/$id.png';

/// Portraits are cropped to the face; animals and produce are shown whole.
bool avatarIsPortrait(String id) => id.startsWith('nv_');
