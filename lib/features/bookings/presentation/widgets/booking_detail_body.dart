import 'package:flutter/material.dart';

import '../../../../core/utils/date_time_format.dart';
import '../../model/booking.dart';
import 'booking_info_row.dart';
import 'booking_status_badge.dart';

class BookingDetailBody extends StatelessWidget {
  const BookingDetailBody({
    super.key,
    required this.booking,
  });

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text(
              'Status',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            BookingStatusBadge(
              status: booking.status,
              statusId: booking.statusId,
            ),
          ],
        ),
        const SizedBox(height: 16),
        BookingInfoRow(label: 'Purpose', value: booking.purpose),
        BookingInfoRow(label: 'Room ID', value: booking.roomId.toString()),
        BookingInfoRow(label: 'User ID', value: booking.userId.toString()),
        BookingInfoRow(
          label: 'Start',
          value: formatDateTime(booking.startTime),
        ),
        BookingInfoRow(
          label: 'End',
          value: formatDateTime(booking.endTime),
        ),
        if (booking.createdAt != null)
          BookingInfoRow(
            label: 'Created',
            value: formatDateTime(booking.createdAt!),
          ),
        if (booking.updatedAt != null)
          BookingInfoRow(
            label: 'Updated',
            value: formatDateTime(booking.updatedAt!),
          ),
      ],
    );
  }
}
