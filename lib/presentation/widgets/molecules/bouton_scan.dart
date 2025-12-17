import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/atomes/icone.dart';

class BoutonScan extends StatelessWidget {
  final Key? keyTuto;
  const BoutonScan({
    this.keyTuto,
    required this.indexOngletActif,
    this.disabled = false,
    this.onTap,
    this.radius,
    this.popRoute = false,
    super.key,
  });

  final double? radius;
  final int indexOngletActif;
  final bool disabled;
  final void Function()? onTap;

  final bool popRoute;

  @override
  Widget build(final BuildContext context) => GestureDetector(
        key: keyTuto,
        onTap: () async {
          if (disabled) {
            return;
          }

          onTap?.call();

          if (popRoute) {
            await Navigator.popAndPushNamed(
              context,
              '/scan',
            );
          } else {
            await Navigator.pushNamedAndRemoveUntil(
              context,
              '/scan',
              (final Route<dynamic> route) => true,
            );
          }
        },
        child: Icone(
          assetName: 'assets/icons/icon_scan.png',
          radius: radius,
        ),
      );
}
