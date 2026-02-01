import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/di/service_locator.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/providers/genre_provider.dart';
import '../widgets/genre_card.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/common/error_widget.dart';

/// Dashboard screen with genre categories from API
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ServiceLocator().genreProvider.loadGenres();
    });
  }

  // Map genre colors for visual variety
  final List<Color> _genreColors = [
    AppColors.accentTeal,
    AppColors.accentPurple,
    AppColors.accentPink,
    AppColors.accentGold,
    AppColors.accentBlue,
    AppColors.accentTeal,
    AppColors.accentPurple,
    AppColors.accentPink,
    AppColors.accentGold,
    AppColors.accentBlue,
  ];

  // Placeholder images for genres (you can replace with actual genre images)
  final List<String> _genreImages = [
    'https://image.tmdb.org/t/p/w500/4BgSWFMW2MJ0dT5metLQEidK8m9.jpg',
    'https://image.tmdb.org/t/p/w500/6PX0r5TRRU5y0jZ70My1romtgSX.jpg',
    'https://image.tmdb.org/t/p/w500/9xjZS2rlVxm8SFx8kPC3aIGCOYQ.jpg',
    'https://image.tmdb.org/t/p/w500/5BwqwxMEjeFtdknF2Qp6V7V5nKx.jpg',
    'https://image.tmdb.org/t/p/w500/7BsvSuDQuoqhWmU2fLDFWb6M4BL.jpg',
    'https://image.tmdb.org/t/p/w500/8Qsr8pvDL3s1jNZQ4HK1d1XlvF1.jpg',
    'https://image.tmdb.org/t/p/w500/6M0j9y6qkY2KVXZ3h5f0bhLqz4R.jpg',
    'https://image.tmdb.org/t/p/w500/9E2y5Q7WlCVNEhP5GiVTJhviZ5.jpg',
    'https://image.tmdb.org/t/p/w500/8uO0gUM8aNqYLs1OsTBQiXu0fEv.jpg',
    'https://image.tmdb.org/t/p/w500/5BwqwxMEjeFtdknF2Qp6V7V5nKx.jpg',
  ];

  Color _getGenreColor(int index) {
    return _genreColors[index % _genreColors.length];
  }

  String _getGenreImage(int index) {
    return _genreImages[index % _genreImages.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 30),
          child: Container(
            height: 80,
            width: MediaQuery.sizeOf(context).width,
            color: AppColors.white,
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/search');
              },
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.divider.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      color: AppColors.textSecondary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'TV shows, movies and more',
                        style: AppTextStyles.searchPlaceholder,
                      ),
                    ),
                    const Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Consumer<GenreProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return GridView.builder(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: 20,
                  top: 20,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: 10,
                itemBuilder: (context, index) => const GenreCardShimmer(),
              );
            }

            if (provider.hasError) {
              return CommonErrorWidget(
                title: 'Error loading genres',
                message: provider.error ?? 'Unknown error',
                onRetry: () => provider.loadGenres(forceRefresh: true),
              );
            }

            final genres = provider.genres;
            if (genres.isEmpty) {
              return Center(
                child: Text(
                  'No genres available',
                  style: AppTextStyles.bodySecondary,
                ),
              );
            }

            return Column(
              children: [
                const SizedBox(height: 15),
                // Genre Grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 20,
                      top: 5,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.5,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: genres.length,
                    itemBuilder: (context, index) {
                      final genre = genres[index];
                      return GenreCard(
                        genre: GenreItem(
                          name: genre.name,
                          imageUrl: _getGenreImage(index),
                          color: _getGenreColor(index),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
