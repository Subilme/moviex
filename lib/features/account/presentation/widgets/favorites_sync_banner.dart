import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/theme/app_theme.dart';
import 'package:moviex/features/account/presentation/providers/favorites_sync_status_provider.dart';

class const FavoritesSyncBanner({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(favoritesSyncStatusProvider);
    return switch (status) {
      FavoritesSyncStatus.idle => const SizedBox.shrink(),
      FavoritesSyncStatus.syncing => const LinearProgressIndicator(
        minHeight: 2,
      ),
      FavoritesSyncStatus.offline => _buildMessage(
        icon: Icons.cloud_off,
        text: "You're offline. Changes will sync when the connection is back.",
      ),
      FavoritesSyncStatus.failed => _buildMessage(
        icon: Icons.sync_problem,
        text: "Couldn't sync with TMDB. Pull down to try again.",
      ),
    };
  }

  Widget _buildMessage({required IconData icon, required String text}) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s8,
      ),
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          Expanded(child: Text(text, style: AppTextStyles.caption)),
        ],
      ),
    );
  }
}
