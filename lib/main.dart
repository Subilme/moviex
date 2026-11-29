import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/app/application.dart';
import 'package:moviex/core/providers/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:talker_riverpod_logger/talker_riverpod_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  await Hive.initFlutter();

  final favoritesBox = await _openFavoritesBox();

  final talker = TalkerFlutter.init(
    settings: TalkerSettings(enabled: kDebugMode),
  );

  runApp(
    ProviderScope(
      retry: (_, _) => null,
      observers: [
        TalkerRiverpodObserver(
          talker: talker,
          settings: TalkerRiverpodLoggerSettings(
            enabled: kDebugMode,
            printProviderDisposed: true,
          ),
        ),
      ],
      overrides: [
        talkerProvider.overrideWithValue(talker),
        sharedPreferencesProvider.overrideWithValue(prefs),
        favoritesBoxProvider.overrideWithValue(favoritesBox),
      ],
      child: const Application(),
    ),
  );
}

/// Opens the favorites box and binds it to [accountId].
///
/// If the box belongs to another account, it is cleared: both the cached
/// movies and the queue of pending changes. The queue must be dropped too,
/// otherwise the previous account's changes would be sent to the new one.
Future<Box<String>> _openFavoritesBox() async {
  const tmdbAccountId = int.fromEnvironment('TMDB_ACCOUNT_ID');

  const accountKey = 'account_id';
  final box = await Hive.openBox<String>('favorites');

  if (box.get(accountKey) != tmdbAccountId.toString()) {
    await box.clear();
    await box.put(accountKey, tmdbAccountId.toString());
  }
  return box;
}
