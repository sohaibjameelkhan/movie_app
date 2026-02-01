import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';
import '../../core/theme/app_text_styles.dart';

/// Custom bottom navigation bar with asset images
class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(27),
          topRight: Radius.circular(27),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            assetPath: AppImages.home,
            label: 'Dashboard',
            index: 0,
            isSelected: currentIndex == 0,
          ),
          _buildNavItem(
            assetPath: AppImages.watchPng,
            label: 'Watch',
            index: 1,
            isSelected: currentIndex == 1,
          ),
          _buildNavItem(
            assetPath: AppImages.media,
            label: 'Media Library',
            index: 2,
            isSelected: currentIndex == 2,
          ),
          _buildNavItem(
            assetPath: AppImages.more,
            label: 'More',
            index: 3,
            isSelected: currentIndex == 3,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String assetPath,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                isSelected ? AppColors.white : AppColors.textSecondary,
                BlendMode.srcIn,
              ),
              child: Image.asset(
                assetPath,
                width: 20,
                height: 20,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to icon if image fails to load
                  return Icon(
                    _getIconForIndex(index),
                    color: isSelected
                        ? AppColors.white
                        : AppColors.textSecondary,
                    size: 24,
                  );
                },
              ),
            ),
            const SizedBox(height: 5),
            Flexible(
              child: Text(
                label,
                style: isSelected
                    ? AppTextStyles.navLabelSelected.copyWith(fontSize: 10)
                    : AppTextStyles.navLabel.copyWith(fontSize: 10),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0:
        return Icons.dashboard_outlined;
      case 1:
        return Icons.play_circle_outline;
      case 2:
        return Icons.library_books_outlined;
      case 3:
        return Icons.more_horiz;
      default:
        return Icons.circle;
    }
  }
}
