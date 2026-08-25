import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);
  void toggleTheme() =>
      emit(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
}
@override
  ThemeMode? fromJson(Map<String, dynamic> json) {
    try {
      final index = json['theme_index'] as int;
      return ThemeMode.values[index];
    } catch (_) {
      return ThemeMode.light;
    }
  }

  // 3. Automatically triggered every single time you 'emit' a new state to write data to disk
  @override
  Map<String, dynamic>? toJson(ThemeMode state) {
    return {'theme_index': state.index};
  }
