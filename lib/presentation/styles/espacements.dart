import 'package:responsive_sizer/responsive_sizer.dart';

class AppEspacements {
  static final double base = 1.w;

  static final double espacementGrille = 3.w;
  static final double tailleCaseParcours = 28.7.w;
  static final double tailleParcoursMoment =
      tailleCaseParcours * 2 + espacementGrille;
  static final double hauteurBandeauVisiteLibre = 15.h;

  static final double espacementLateralPage = 4.w;
  static final double espacementIconeTitre = 1.5.w;

  static final double tresPetit = 6.sp; // = ...w
  static final double petit = 12.sp;
  static final double normal = 16.sp;
  static final double moyenGrand = 20.sp;
  static final double grand = 24.sp;
  static final double tresGrand = 32.sp;
  static final double enorme = 40.sp;
}
