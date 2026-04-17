import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'services/database_service.dart';
import 'services/image_picker_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _configureDatabaseFactory();

  final databaseService = DatabaseService();
  await databaseService.initialize();

  runApp(
    CaaApp(
      databaseService: databaseService,
      imagePickerService: ImagePickerService(),
    ),
  );
}

void _configureDatabaseFactory() {
  if (kIsWeb) {
    return;
  }

  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}
