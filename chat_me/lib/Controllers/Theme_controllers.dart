import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeController extends GetxController {
  final Rx<ThemeMode> thememode = ThemeMode.light.obs;
  static const String key = "isDark";

  Future<void> toggletheme(bool isdark) async {
    thememode.value = isdark ? ThemeMode.dark : ThemeMode.light;
  }
}
