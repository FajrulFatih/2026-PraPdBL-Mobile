import 'package:flutter/material.dart';

import '../../data/booking_api.dart';
import '../../model/booking.dart';
import '../../../../services/api_client.dart';
import '../widgets/booking_form.dart';

class BookingEditPage extends StatelessWidget {
  const BookingEditPage({
    super.key,
    required this.bookingApi,
    required this.booking,
  });

  final BookingApi bookingApi;
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: BookingForm(
          initialBooking: booking,
          submitLabel: 'Save Changes',
          onSubmit: (data) async {
            try {
              await bookingApi.updateBooking(
                booking.id,
                BookingCreateRequest(
                  bookingId: booking.id,
                  roomId: data.roomId,
                  userId: data.userId,
                  purpose: data.purpose,
                  startTime: data.startTime,
                  endTime: data.endTime,
                ),
              );
              if (!context.mounted) return;
              Navigator.of(context).pop(true);
            } catch (error) {
              if (!context.mounted) return;
              if (error is HttpException) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Failed to update booking. (${error.statusCode}) ${error.body}',
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to update booking. ${error.toString()}')),
                );
              }
            }
          },
        ),
      ),
    );
  }
}
