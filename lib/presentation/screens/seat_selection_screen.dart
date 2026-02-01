import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';

/// Seat selection screen matching design exactly
class SeatSelectionScreen extends StatefulWidget {
  final int movieId;
  final String movieTitle;
  final DateTime selectedDate;
  final String showtime;
  final String hall;

  const SeatSelectionScreen({
    super.key,
    required this.movieId,
    required this.movieTitle,
    required this.selectedDate,
    required this.showtime,
    required this.hall,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final Set<String> _selectedSeats = {};
  final int _rows = 10;
  final int _seatsPerRow = 12;
  double _zoomLevel = 1.0;

  void _toggleSeat(int row, int seat) {
    final seatId = '${row + 1} / ${seat + 1}';
    setState(() {
      if (_selectedSeats.contains(seatId)) {
        _selectedSeats.remove(seatId);
      } else {
        // Check if seat is available
        if (_getSeatColor(row, seat) != AppColors.textSecondary) {
          _selectedSeats.add(seatId);
        }
      }
    });
  }

  Color _getSeatColor(int row, int seat) {
    final seatId = '${row + 1} / ${seat + 1}';

    // Mark some seats as occupied (grey)
    final occupiedSeats = {
      '1 / 3',
      '2 / 5',
      '2 / 6',
      '3 / 7',
      '4 / 2',
      '4 / 3',
      '5 / 9',
      '6 / 4',
      '6 / 5',
      '7 / 6',
      '7 / 7',
      '8 / 8',
      '9 / 4',
    };
    if (occupiedSeats.contains(seatId)) {
      return AppColors.textSecondary; // Grey - Not available
    }

    // Row 10 is VIP (purple)
    if (row == 9) {
      if (_selectedSeats.contains(seatId)) {
        return AppColors.accentGold; // Gold - Selected VIP
      }
      return AppColors.accentPurple; // Purple - VIP
    }

    // Selected seats (gold/orange)
    if (_selectedSeats.contains(seatId)) {
      return AppColors.accentGold; // Gold - Selected
    }

    // Regular available seats (light blue)
    return AppColors.accentBlue; // Light blue - Regular available
  }

  int _calculateTotal() {
    int total = 0;
    for (final seat in _selectedSeats) {
      final parts = seat.split(' / ');
      final row = int.tryParse(parts[0]) ?? 0;
      if (row == 10) {
        total += 150; // VIP
      } else {
        total += 50; // Regular
      }
    }
    return total;
  }

  String _formatDate(DateTime date) {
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
  }

  String _getSelectedSeatSummary() {
    if (_selectedSeats.isEmpty) return '';

    // Group seats by row
    final rowGroups = <int, List<String>>{};
    for (final seat in _selectedSeats) {
      final parts = seat.split(' / ');
      final row = int.tryParse(parts[0]) ?? 0;
      if (!rowGroups.containsKey(row)) {
        rowGroups[row] = [];
      }
      rowGroups[row]!.add(seat);
    }

    // Format: "4 / 3 row" means 4 seats in row 3
    final summaries = rowGroups.entries
        .map((entry) {
          return '${entry.value.length} / ${entry.key} row';
        })
        .join(', ');

    return summaries;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        leading: SizedBox(),
        bottom: PreferredSize(
          preferredSize: Size(40, 20),

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: SvgPicture.asset(
                    AppImages.arrowBack,
                    width: 20,
                    height: 20,
                    colorFilter: const ColorFilter.mode(
                      AppColors.black,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        widget.movieTitle,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatDate(widget.selectedDate)} | ${widget.showtime} ${widget.hall}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.accentBlue,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24), // Balance for back button
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button and title

            // Screen indicator with curved line
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Curved line (using image if available, otherwise custom)
                  Image.asset(
                    AppImages.screen,
                    height: 40,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback to custom curved line
                      return CustomPaint(
                        size: const Size(double.infinity, 40),
                        painter: _CurvedLinePainter(),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Seat grid with zoom controls
            Expanded(
              child: Stack(
                children: [
                  // Seat grid
                  SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Transform.scale(
                      scale: _zoomLevel,
                      alignment: Alignment.topCenter,
                      child: Column(
                        children: [
                          ...List.generate(_rows, (row) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  // Row number
                                  SizedBox(
                                    width: 30,
                                    child: Text(
                                      '${row + 1}',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.black,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Seats
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(_seatsPerRow, (
                                        seat,
                                      ) {
                                        return _buildSeat(row, seat);
                                      }),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),

                  // Zoom controls on the right
                  Positioned(
                    right: 16,

                    bottom: 16,
                    child: Column(
                      children: [
                        _buildZoomButton(
                          icon: Icons.add,
                          onTap: () {
                            setState(() {
                              _zoomLevel = (_zoomLevel + 0.1).clamp(1.0, 2.0);
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        _buildZoomButton(
                          icon: Icons.remove,
                          onTap: () {
                            setState(() {
                              _zoomLevel = (_zoomLevel - 0.1).clamp(1.0, 2.0);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom panel with legend, summary, and button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 10),
                  // Legend
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildLegendItem(
                          color: AppColors.accentGold,
                          label: 'Selected',
                        ),
                        const SizedBox(width: 12),
                        _buildLegendItem(
                          color: AppColors.textSecondary,
                          label: 'Not available',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildLegendItem(
                          color: AppColors.accentPurple,
                          label: 'VIP (150\$)',
                        ),
                        const SizedBox(width: 12),
                        _buildLegendItem(
                          color: AppColors.accentBlue,
                          label: 'Regular (50 \$)',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Selected seat summary
                  if (_selectedSeats.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _getSelectedSeatSummary(),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedSeats.clear();
                              });
                            },
                            child: const Icon(
                              Icons.close,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_selectedSeats.isNotEmpty) const SizedBox(height: 16),

                  // Total price and proceed button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Total price
                      Expanded(
                        flex: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Price',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                '\$ ${_calculateTotal()}',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 10),

                      // Proceed to pay button
                      Expanded(
                        flex: 5,
                        child: ElevatedButton(
                          onPressed: _selectedSeats.isEmpty
                              ? null
                              : () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${_selectedSeats.length} seat(s) selected. Proceeding to payment...',
                                      ),
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentBlue,
                            foregroundColor: AppColors.white,
                            disabledBackgroundColor: AppColors.divider,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Proceed to pay',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeat(int row, int seat) {
    final seatColor = _getSeatColor(row, seat);
    final isOccupied = seatColor == AppColors.textSecondary;

    return GestureDetector(
      onTap: isOccupied ? null : () => _toggleSeat(row, seat),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: seatColor,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: AppColors.black),
      ),
    );
  }
}

/// Custom painter for curved line (fallback if image not available)
class _CurvedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accentBlue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0, size.height);
    path.quadraticBezierTo(
      size.width / 2,
      size.height * 0.3,
      size.width,
      size.height,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
