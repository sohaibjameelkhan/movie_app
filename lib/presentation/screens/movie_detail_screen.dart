import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';
import '../../core/di/service_locator.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/providers/movie_detail_provider.dart';
import '../../domain/providers/video_provider.dart';
import '../widgets/common/error_widget.dart';
import '../widgets/shimmer_loading.dart';
import 'booking_date_screen.dart';
import 'trailer_player_screen.dart';

/// Movie detail screen matching design exactly
class MovieDetailScreen extends StatefulWidget {
  final int movieId;

  const MovieDetailScreen({super.key, required this.movieId});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ServiceLocator().movieDetailProvider.loadMovieDetails(widget.movieId);
      ServiceLocator().videoProvider.loadVideos(widget.movieId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<MovieDetailProvider, VideoProvider>(
      builder: (context, detailProvider, videoProvider, _) {
        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: detailProvider.hasError
              ? AppBar(
                  backgroundColor: AppColors.white,
                  elevation: 0,
                  leading: IconButton(
                    icon: SvgPicture.asset(
                      AppImages.arrowBack,
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        AppColors.black,
                        BlendMode.srcIn,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                )
              : null,
          body: _buildBody(context, detailProvider, videoProvider),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    MovieDetailProvider detailProvider,
    VideoProvider videoProvider,
  ) {
    if (detailProvider.isLoading) {
      return const ShimmerMovieDetail();
    }

    if (detailProvider.hasError) {
      final isServerDown =
          detailProvider.error?.toLowerCase().contains('server is down') ??
          false;
      return CommonErrorWidget(
        title: isServerDown ? 'Server is down' : 'Error loading movie details',
        message: detailProvider.error ?? 'Unknown error',
        icon: isServerDown ? Icons.cloud_off : Icons.error_outline,
        onRetry: () {
          detailProvider.loadMovieDetails(widget.movieId, forceRefresh: true);
        },
      );
    }

    final movie = detailProvider.movieDetail;
    if (movie == null) {
      return const Center(child: Text('Movie not found'));
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // Top Section: Movie Poster with Overlay
          _buildTopSection(context, movie, videoProvider),
          // Bottom Section: Genres and Overview
          _buildBottomSection(context, movie),
        ],
      ),
    );
  }

  Widget _buildTopSection(
    BuildContext context,
    dynamic movie,
    VideoProvider videoProvider,
  ) {
    return Stack(
      children: [
        // Movie Poster Background
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: movie.backdropUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(color: AppColors.divider),
            errorWidget: (context, url, error) =>
                Container(color: AppColors.divider),
          ),
        ),
        // Back Button with "Watch" text
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, top: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: SvgPicture.asset(
                    AppImages.arrowBack,
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppColors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Text(
                  'Watch',
                  style: AppTextStyles.heading5.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Movie Title, Release Date, and Buttons Overlay
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Movie Title (Golden/Stylized)
                Text(
                  movie.title,
                  style: AppTextStyles.movieTitleLarge.copyWith(height: 1.2),
                ),
                const SizedBox(height: 8),
                // Release Date
                if (movie.releaseDate != null)
                  Text(
                    'In Theaters ${_formatDate(movie.releaseDate!)}',
                    style: AppTextStyles.releaseDate,
                  ),
                const SizedBox(height: 24),
                // Get Tickets Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookingDateScreen(
                              movieId: widget.movieId,
                              movieTitle: movie.title,
                              releaseDate: movie.releaseDate,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentBlue,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Get Tickets',
                        style: AppTextStyles.buttonText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Watch Trailer Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: videoProvider.firstTrailer != null
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TrailerPlayerScreen(
                                    videoKey: videoProvider.firstTrailer!.key,
                                  ),
                                ),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.play_circle_outline, size: 20),
                      label: const Text(
                        'Watch Trailer',
                        style: AppTextStyles.buttonText,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.white,
                        side: const BorderSide(
                          color: AppColors.white,
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSection(BuildContext context, dynamic movie) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Genres Section
          const Text(
            'Genres',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 12),
          if (movie.genres.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: movie.genres.asMap().entries.map<Widget>((entry) {
                final index = entry.key;
                final genre = entry.value;
                final colors = [
                  AppColors.accentTeal,
                  AppColors.accentPink,
                  AppColors.accentPurple,
                  AppColors.accentGold,
                ];
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors[index % colors.length],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    genre,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                    ),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 15),

          Divider(color: AppColors.divider.withValues(alpha: 0.4)),

          const SizedBox(height: 15),
          // Overview Section
          const Text(
            'Overview',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            movie.overview ?? 'No overview available',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}
