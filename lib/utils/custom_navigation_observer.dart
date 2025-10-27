import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/audioAnecdote/audio_anecdote_cubit.dart';

class CustomNavigatorObserver extends NavigatorObserver {
  @override
  void didPop(final Route<dynamic> route, final Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _handleNavigation();
  }

  @override
  void didPush(final Route<dynamic> route, final Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _handleNavigation();
  }

  void _handleNavigation() {
    final BuildContext? context = navigator?.context;
    if (context != null) {
      unawaited(BlocProvider.of<AudioAnecdoteCubit>(context).supprimerChaqueAudioPlayer());
    }
  }
}
