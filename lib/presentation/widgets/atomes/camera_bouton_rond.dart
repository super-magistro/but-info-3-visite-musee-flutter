import 'package:flutter/material.dart';

class CameraBoutonRond extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const CameraBoutonRond({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.black, size: 28),
        onPressed: onTap,
      ),
    );
  }
}
