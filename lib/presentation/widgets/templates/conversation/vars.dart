import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';

enum ConversationTheme { CLAIR, SOMBRE }

const int temporisationDefaut = 1500;
const int temporisationMessagesTransitions = 3000;
const Color claire = AppCouleurs.blanc;
const Color sombre = AppCouleurs.gris;

final int tailleAvatar = Device.screenType == ScreenType.mobile ? 15 : 10;

final int tailleMessage = Device.screenType == ScreenType.mobile ? 85 : 90;
