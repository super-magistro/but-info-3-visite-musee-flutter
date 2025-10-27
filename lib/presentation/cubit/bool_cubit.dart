import 'package:flutter_bloc/flutter_bloc.dart';

class BoolCubit extends Cubit<bool> {
  BoolCubit(
    final bool initialState,
  ) : super(initialState);

  void toggle() => emit(!state);
}
