// Ảnh đại diện: the round picture next to a farm's name, and the picker
// (lib/core/avatars.dart).

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/avatars.dart';
import '../core/farm.dart';
import '../render/sprites.dart';
import 'bond_sheet.dart' show Portrait;
import 'widgets.dart';

/// A farm's picture in a circle; '' (or one this game does not know) shows
/// the default rice sheaf.
class Avatar extends StatelessWidget {
  final String id;
  final double size;
  const Avatar(this.id, {super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    final tagged = avatarOf(id);
    final av = avatarBase(tagged);
    final fr = frames[avatarFrame(tagged)];
    final img = av.isEmpty ? null : Sprites.image(av);
    final Widget child;
    if (img == null) {
      child = Text('🌾', style: TextStyle(fontSize: size * .52));
    } else if (avatarIsFolk(av)) {
      child = RawImage(image: img, width: size, height: size, fit: BoxFit.cover, filterQuality: FilterQuality.medium);
    } else if (avatarIsPortrait(av)) {
      child = Transform.scale(
        scale: 1.25,
        alignment: Alignment(Portrait.faceX[av.substring(3)] ?? 0, -1),
        child: RawImage(
          image: img,
          width: size,
          height: size,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.medium,
        ),
      );
    } else {
      child = Padding(
        padding: EdgeInsets.all(size * .1),
        child: RawImage(image: img, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
      );
    }
    final pic = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(color: Color(0xFFFFE9B8), shape: BoxShape.circle),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: fr != null
            ? Border.all(color: frameColors[fr.tier].$1, width: math.max(2.2, size * .085))
            : Border.all(color: const Color(0xFFD9B97A), width: size >= 40 ? 2 : 1.4),
      ),
      child: child,
    );
    if (fr == null) return pic;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
        pic,
        // a thin light rim inside the frame, so it reads as metal
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              margin: EdgeInsets.all(math.max(2.2, size * .085) - .6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: frameColors[fr.tier].$2, width: math.max(.8, size * .025)),
              ),
            ),
          ),
        ),
        if (size >= 26)
          Positioned(
            right: -size * .06,
            bottom: -size * .06,
            child: Container(
              width: size * .42,
              height: size * .42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: frameColors[fr.tier].$1,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: math.max(1, size * .03)),
              ),
              child: Text(fr.icon, style: TextStyle(fontSize: size * .22, height: 1)),
            ),
          ),
      ]),
    );
  }
}

/// Frame colours by tier (1 đồng, 2 bạc, 3 vàng): the ring and its rim.
const frameColors = [
  (Color(0xFFD9B97A), Color(0xFFFFF3D6)),
  (Color(0xFFB8733A), Color(0xFFF2C79B)),
  (Color(0xFF9EA7B0), Color(0xFFF1F4F6)),
  (Color(0xFFE0A800), Color(0xFFFFF0A8)),
];

Widget _frameCell(BuildContext d, Farm farm, String fr) {
  final owned = fr.isEmpty || farm.framesOwned.contains(fr);
  final on = farm.frame == fr;
  return GestureDetector(
    onTap: owned ? () => Navigator.pop(d, 'f:$fr') : null,
    child: Tooltip(
      message: fr.isEmpty ? 'Không khung' : frames[fr]!.name,
      child: Opacity(
        opacity: owned ? 1 : .3,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: on ? green : Colors.transparent, width: 3),
          ),
          child: LayoutBuilder(
            builder: (_, c) => Stack(alignment: Alignment.center, children: [
              Avatar(avatarWithFrame(farm.avatar, fr), size: c.maxWidth * .86),
              if (!owned) const Text('🔒', style: TextStyle(fontSize: 16)),
            ]),
          ),
        ),
      ),
    ),
  );
}

/// Lets the player pick [farm]'s picture. True if it changed.
Future<bool> pickAvatar(BuildContext context, Farm farm) async {
  final pick = await showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      backgroundColor: cream,
      title: const Text(
        'Ảnh đại diện',
        style: TextStyle(color: brown, fontWeight: FontWeight.w900),
      ),
      contentPadding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hiện cạnh tên nông trại ở kênh chat, bảng xếp hạng và bản đồ làng.',
              style: TextStyle(color: brownLight, fontSize: 12.5),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final id in avatars.where((id) => !avatarIsFolk(id) || Sprites.has(id)))
                    GestureDetector(
                      onTap: () => Navigator.pop(d, id),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: id == farm.avatar ? green : Colors.transparent, width: 3),
                        ),
                        child: LayoutBuilder(builder: (_, c) => Avatar(id, size: c.maxWidth)),
                      ),
                    ),
                  // Khung ảnh: earned at the Hội làng (farm_hoi.dart)
                  for (final fr in ['', ...frames.keys])
                    _frameCell(d, farm, fr),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Khung ảnh: đạt danh hiệu trò chơi ở Hội làng cuối tuần để mở khung đồng, bạc, vàng.',
              style: TextStyle(color: brownLight, fontSize: 11.5),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Đóng'))],
    ),
  );
  if (pick == null || pick == farm.avatar) return false;
  if (pick.startsWith('f:')) {
    final fr = pick.substring(2);
    if (fr == farm.frame || farm.setFrame(fr) != null) return false;
    return true;
  }
  farm.avatar = pick;
  farm.rev++; // saves (and later uploads) the new picture
  return true;
}
