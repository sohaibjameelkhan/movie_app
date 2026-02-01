import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';
import 'seat_selection_screen.dart';

/// Booking showtime selection screen matching design
class BookingShowtimeScreen extends StatefulWidget {
  final int movieId;
  final String movieTitle;
  final DateTime selectedDate;
  final String? releaseDate;

  const BookingShowtimeScreen({
    super.key,
    required this.movieId,
    required this.movieTitle,
    required this.selectedDate,
    this.releaseDate,
  });

  @override
  State<BookingShowtimeScreen> createState() => _BookingShowtimeScreenState();
}

class _BookingShowtimeScreenState extends State<BookingShowtimeScreen> {
  DateTime? _selectedDate;
  String? _selectedShowtime;
  String? _selectedHall;

  final List<Map<String, dynamic>> _showtimes = [
    {'time': '12:30', 'hall': 'Cinetech + Hall 1', 'price': 50, 'bonus': 2500},
    {'time': '13:30', 'hall': 'Cinetech', 'price': 75, 'bonus': 300},
    {'time': '15:00', 'hall': 'Cinetech + Hall 1', 'price': 50, 'bonus': 2500},
    {'time': '17:30', 'hall': 'Cinetech + Hall 3', 'price': 100, 'bonus': 5000},
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.selectedDate;
  }

  List<DateTime> _getAvailableDates() {
    final dates = <DateTime>[];
    final today = DateTime.now();
    for (int i = 0; i < 7; i++) {
      dates.add(today.add(Duration(days: i)));
    }
    return dates;
  }

  String _formatDateShort(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }


  @override
  Widget build(BuildContext context) {
    final availableDates = _getAvailableDates();

    return Column(
      children: [
        // Date Selection Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              const Text(
                'Date',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: availableDates.length,
                  itemBuilder: (context, index) {
                    final date = availableDates[index];
                    final isSelected =
                        _selectedDate?.day == date.day &&
                        _selectedDate?.month == date.month &&
                        _selectedDate?.year == date.year;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDate = date;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.accentBlue
                              : AppColors.divider,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Center(
                          child: Text(
                            _formatDateShort(date),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.black,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // Showtime Selection Section
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _showtimes.length,
                  itemBuilder: (context, index) {
                    final showtime = _showtimes[index];
                    final key = '${showtime['time']}_${showtime['hall']}';
                    final isSelected = _selectedShowtime == key;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedShowtime = key;
                          _selectedHall = showtime['hall'] as String;
                        });
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${showtime['time']}',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.black,
                                ),
                              ),
                              Text(
                                ' ${showtime['hall']}',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Seat Layout Preview
                          Container(
                            width: 280,
                            margin: const EdgeInsets.only(right: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accentBlue
                                    : AppColors.divider,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      AppImages.mapImage,
                                      height: 150,
                                      width: 150,
                                    ),
                                  ],
                                ),
                                // Expanded(child: _buildSeatLayoutPreview()),
                                const SizedBox(height: 12),

                                // Price Information
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSecondary,
                              ),
                              children: [
                                const TextSpan(text: 'From '),
                                TextSpan(
                                  text: '\$${showtime['price']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.black,
                                  ),
                                ),
                                const TextSpan(text: ' or '),
                                TextSpan(
                                  text: '${showtime['bonus']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.black,
                                  ),
                                ),
                                const TextSpan(text: ' bonus'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // Select Seats Button
        Container(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _selectedShowtime != null
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SeatSelectionScreen(
                          movieId: widget.movieId,
                          movieTitle: widget.movieTitle,
                          selectedDate: _selectedDate!,
                          showtime: _selectedShowtime!.split('_')[0],
                          hall: _selectedHall!,
                        ),
                      ),
                    );
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
              foregroundColor: AppColors.white,
              disabledBackgroundColor: AppColors.divider,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Select Seats',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
