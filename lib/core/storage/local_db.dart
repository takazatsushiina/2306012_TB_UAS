import 'package:hive_flutter/hive_flutter.dart';

class LocalDb {
  static const String wishlistBox = 'wishlist_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(wishlistBox);
  }

  static Box<Map> get wishlistBoxInstance => Hive.box<Map>(wishlistBox);
}
