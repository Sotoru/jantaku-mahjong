import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:jantaku_mahjong/audio.dart';
import 'package:jantaku_mahjong/data/db.dart';

import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  // A fresh in-memory database for every container.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  AppDb.open = () => DatabaseConnection(
    NativeDatabase.memory(),
    closeStreamsSynchronously: true,
  );
  audioEnabled = false;
  await testMain();
}
