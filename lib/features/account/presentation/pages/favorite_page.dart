import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/theme/app_theme.dart';
import 'package:moviex/core/widgets/empty_state_view.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/features/account/presentation/providers/favorites_notifier.dart';
import 'package:moviex/features/account/presentation/providers/favorites_sync_status_provider.dart';
import 'package:moviex/features/account/presentation/widgets/favorites_sync_banner.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/presentation/routes/movies_routes.dart';

class FavoritePage extends ConsumerWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(appBar: buildAppBar(), body: buildBody(ref));
  }

  PreferredSizeWidget buildAppBar() {
    return AppBar(title: Text("Favorites"));
  }

  Widget buildBody(WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesNotifierProvider);
    final isSyncing =
        ref.watch(favoritesSyncStatusProvider) == FavoritesSyncStatus.syncing;
    return Column(
      children: [
        const FavoritesSyncBanner(),
        Expanded(
          child: favoritesAsync.when(
            data: (data) => data.isEmpty
                ? isSyncing
                      ? _buildLoading()
                      : _buildEmpty(ref)
                : _buildData(ref, data.values.toList()),
            error: (error, stackTrace) => buildError(error, ref),
            loading: _buildLoading,
          ),
        ),
      ],
    );
  }

  Widget _buildLoading() => Center(child: CircularProgressIndicator());

  Widget _buildEmpty(WidgetRef ref) {
    return EmptyStateView(
      message: "No favorites yet",
      icon: Icons.favorite_border,
      actionText: "Refresh",
      onAction: () => ref.read(favoritesNotifierProvider.notifier).refresh(),
    );
  }

  Widget _buildData(WidgetRef ref, List<Movie> movies) {
    return RefreshIndicator(
      onRefresh: () => ref.read(favoritesNotifierProvider.notifier).refresh(),
      child: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.s16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.s12,
          crossAxisSpacing: AppSpacing.s12,
          childAspectRatio: 140 / 190,
        ),
        itemBuilder: (context, index) => MovieCard(
          movie: movies[index],
          onTap: () => MovieDetailRoute(movies[index].id).push(context),
        ),
        itemCount: movies.length,
      ),
    );
  }

  Widget buildError(Object error, WidgetRef ref) {
    final errorString = error is FailureException
        ? error.failure.message
        : error.toString();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        spacing: AppSpacing.s16,
        mainAxisAlignment: .center,
        crossAxisAlignment: .stretch,
        children: [
          Text(
            errorString,
            style: AppTextStyles.titleMedium,
            textAlign: TextAlign.center,
          ),
          ElevatedButton(
            onPressed: () =>
                ref.read(favoritesNotifierProvider.notifier).refresh(),
            child: Text("Refresh"),
          ),
        ],
      ),
    );
  }
}
