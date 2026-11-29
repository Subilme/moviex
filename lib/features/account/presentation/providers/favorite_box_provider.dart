import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:moviex/core/providers/tmdb_credentials.dart';

/// Box with locally stored favorites (source of truth for the UI).
/// Opened in `main()` and overridden in the root `ProviderScope`.
final favoritesBoxProvider = FutureProvider<Box<String>>((Ref ref) async {
  final accountId = ref.read(accountIdProvider);
  final box = await Hive.openBox<String>('favorites_$accountId');
  return box;
});
