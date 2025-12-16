import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class QuizCase extends StatelessWidget {
  final String titre;
  final Color couleur;
  final VoidCallback onTap;

  const QuizCase({
    required this.titre,
    required this.couleur,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 1.h),
        padding: EdgeInsets.symmetric(vertical: 2.h),
        width: double.infinity,
        decoration: BoxDecoration(
          color: couleur.withOpacity(0.8),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            titre,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            ),
          ),
        ),
      ),
    );
  }
}