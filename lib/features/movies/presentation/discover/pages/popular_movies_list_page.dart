import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/theme/app_theme.dart';
import 'package:moviex/core/widgets/empty_state_view.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/features/movies/presentation/discover/providers/popular_movies_notifier.dart';
import 'package:moviex/features/movies/presentation/routes/movies_routes.dart';

class const PopularMoviesListPage({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(appBar: buildAppBar(), body: buildBody(ref));
  }

  PreferredSizeWidget buildAppBar() {
    return AppBar(title: const Text("Popular"));
  }

  Widget buildBody(WidgetRef ref) {
    final moviesAsync = ref.watch(popularMoviesNotifierProvider);

    return moviesAsync.when(
      data: (data) => data.movies.isEmpty
          ? _buildEmpty(ref)
          : _buildData(ref, data, MediaQuery.textScalerOf(ref.context)),
      error: (error, stackTrace) => buildError(error, ref),
      loading: _buildLoading,
    );
  }

  Widget _buildData(WidgetRef ref, PopularState state, TextScaler textScaler) {
    // The height follows the content of MovieCard, not the width of the cell:
    // poster, gap, title line and rating row.
    final cardHeight =
        180 +
        AppSpacing.s8 +
        textScaler.scale(AppTextStyles.titleLarge.fontSize!) * 1.5 +
        math.max(16, textScaler.scale(AppTextStyles.caption.fontSize!) * 1.5);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(popularMoviesNotifierProvider);
        await ref.read(popularMoviesNotifierProvider.future);
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.axis == Axis.vertical &&
              notification.metrics.extentAfter < 500 &&
              state.hasMore &&
              !state.isLoadingMore) {
            ref.read(popularMoviesNotifierProvider.notifier).loadMore();
          }
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.s12,
                  crossAxisSpacing: AppSpacing.s12,
                  mainAxisExtent: cardHeight,
                ),
                itemBuilder: (BuildContext context, int index) {
                  return MovieCard(
                    movie: state.movies[index],
                    onTap: () =>
                        MovieDetailRoute(state.movies[index].id).push(context),
                  );
                },
                itemCount: state.movies.length,
              ),
            ),
            SliverToBoxAdapter(child: _buildPaginationFooter(ref, state)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaginationFooter(WidgetRef ref, PopularState state) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.s16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          spacing: AppSpacing.s8,
          children: [
            Text(state.loadMoreError!.message, textAlign: TextAlign.center),
            TextButton(
              onPressed: () =>
                  ref.read(popularMoviesNotifierProvider.notifier).loadMore(),
              child: const Text("Try again"),
            ),
          ],
        ),
      );
    }

    return const SizedBox(height: AppSpacing.s16);
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildEmpty(WidgetRef ref) {
    return EmptyStateView(
      message: "No popular movies",
      icon: Icons.movie_outlined,
      actionText: "Refresh",
      onAction: () => ref.invalidate(popularMoviesNotifierProvider),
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
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            errorString,
            style: AppTextStyles.titleMedium,
            textAlign: TextAlign.center,
          ),
          ElevatedButton(
            onPressed: () => ref.invalidate(popularMoviesNotifierProvider),
            child: const Text("Refresh"),
          ),
        ],
      ),
    );
  }
}
