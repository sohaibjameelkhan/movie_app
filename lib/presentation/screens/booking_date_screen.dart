import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';
import 'booking_showtime_screen.dart';

/// Booking date selection screen
class BookingDateScreen extends StatefulWidget {
  final int movieId;
  final String movieTitle;
  final String? releaseDate;

  const BookingDateScreen({
    super.key,
    required this.movieId,
    required this.movieTitle,
    this.releaseDate,
  });

  @override
  State<BookingDateScreen> createState() => _BookingDateScreenState();
}

class _BookingDateScreenState extends State<BookingDateScreen> {
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              widget.movieTitle,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
            if (widget.releaseDate != null)
              Text(
                'In Theaters ${_formatDateLong(widget.releaseDate!)}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.accentBlue,
                ),
              ),
          ],
        ),
        centerTitle: true,
      ),
      body: _selectedDate != null
          ? BookingShowtimeScreen(
              movieId: widget.movieId,
              movieTitle: widget.movieTitle,
              selectedDate: _selectedDate!,
              releaseDate: widget.releaseDate,
            )
          : const SizedBox(),
    );
  }

  String _formatDateLong(String dateStr) {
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
