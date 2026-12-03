// Ảnh đại diện: the round picture next to a farm's name, and the picker
// (lib/core/avatars.dart).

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
    final av = avatarOf(id);
    final img = av.isEmpty ? null : Sprites.image(av);
    final Widget child;
    if (img == null) {
      child = Text('🌾', style: TextStyle(fontSize: size * .52));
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
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(color: Color(0xFFFFE9B8), shape: BoxShape.circle),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD9B97A), width: size >= 40 ? 2 : 1.4),
      ),
      child: child,
    );
  }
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
                  for (final id in avatars)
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
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Đóng'))],
    ),
  );
  if (pick == null || pick == farm.avatar) return false;
  farm.avatar = pick;
  farm.rev++; // saves (and later uploads) the new picture
  return true;
}
