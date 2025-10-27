import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

class Avatar extends StatelessWidget {
  const Avatar({
    required this.avatar,
    super.key,
  });

  final String avatar;

  @override
  Widget build(final BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipOval(
          child: Image(
            image: ImageStockage(avatar),
          ),
        ),
      );
}
