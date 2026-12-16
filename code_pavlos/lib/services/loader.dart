import 'dart:nativewrappers/_internal/vm/lib/ffi_native_type_patch.dart';

import 'package:shared_preferences/shared_preferences.dart';

class Loader{
  static const String _key = 'points';
  static Future<double> loadPoints()async{
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_key) ?? 0;
  }

  static Future<void> savePoints(double points) async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_key, points);
  }

}