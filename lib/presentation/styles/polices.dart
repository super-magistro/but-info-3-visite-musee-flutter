import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/variables.dart';

class AppPolices {
  static final TextStyle grandTitre = GoogleFonts.poppins(
    fontSize: 20.5.sp,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
    height: 1.3,
  );

  static final TextStyle titre1 = GoogleFonts.poppins(
    fontSize: 19.sp,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle titre2 = GoogleFonts.poppins(
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
    height: 1.2,
  );

  static final TextStyle titre3 = GoogleFonts.poppins(
    fontSize: 17.sp,
    fontWeight: FontWeight.w300,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle titre3enGras = GoogleFonts.poppins(
    fontSize: 19.sp,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle titre4enGras = GoogleFonts.poppins(
    fontSize: 20.sp,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle boutonTexte1 = GoogleFonts.poppins(
    fontSize: 20.sp,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle normalTexte = GoogleFonts.poppins(
    fontSize: Device.width < petitEcran
        ? 5.w
        : Device.width > grandEcran
            ? 4.w
            : 4.4.w,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle paragrapheTexte = GoogleFonts.poppins(
    fontSize: Device.width < petitEcran
        ? 4.w
        : Device.width > grandEcran
            ? 3.w
            : 3.w,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle paragrapheTexteEnGras = GoogleFonts.poppins(
    fontSize: Device.width < petitEcran
        ? 4.w
        : Device.width > grandEcran
            ? 3.w
            : 3.w,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle paragrapheTexte1 = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle petitTexte = GoogleFonts.poppins(
    fontSize: Device.screenType == ScreenType.tablet ? 14.sp : 16.sp,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle corpsDeTexte = GoogleFonts.poppins(
    fontSize: Device.screenType == ScreenType.tablet ? 14.sp : 16.sp,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
    color: AppCouleurs.blancFonce,
    letterSpacing: 0,
  );

  static final TextStyle petitTexteMisEnAvant = petitTexte.copyWith(
    fontWeight: FontWeight.bold,
    fontSize: Device.screenType == ScreenType.tablet ? 3.w : 4.w,
    decorationThickness: 2,
    color: AppCouleurs.principale,
  );

  static final TextStyle grandTexte = GoogleFonts.poppins(
    fontSize: Device.width < 750
        ? 22.sp
        : Device.width > 1800
            ? 17.sp
            : 20.sp,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle speedDialTexte = GoogleFonts.poppins(
    fontSize: Device.width < petitEcran
        ? 18.sp
        : Device.width > grandEcran
            ? 16.sp
            : 16.sp,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle creditTexte = GoogleFonts.poppins(
    fontSize: Device.width < petitEcran
        ? 15.sp
        : Device.width > grandEcran
            ? 15.sp
            : 15.sp,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
    color: AppCouleurs.blanc,
  );

  static final TextStyle citation = GoogleFonts.poppins(
    fontSize: Device.screenType == ScreenType.tablet ? 12.sp : 14.sp,
    fontWeight: FontWeight.w300,
    fontStyle: FontStyle.italic,
    decoration: TextDecoration.none,
    color: AppCouleurs.noir,
    letterSpacing: 0,
  );

  static final TextStyle EventZarafa = GoogleFonts.poppins(
    fontSize: Device.screenType == ScreenType.tablet ? 22.sp : 19.sp,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    color: AppCouleurs.principale,
  );

  static final TextStyle EventZarafaStroke = GoogleFonts.poppins(
    fontSize: Device.screenType == ScreenType.tablet ? 22.sp : 19.sp,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
    foreground: Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = Device.screenType == ScreenType.tablet ? 4 : 3
      ..color = AppCouleurs.blanc,
  );
}
