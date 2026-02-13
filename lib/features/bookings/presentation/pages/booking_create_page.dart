import 'package:flutter/material.dart';

import '../../data/booking_api.dart';
import '../../model/booking.dart';
import '../../../../services/api_client.dart';
import '../widgets/booking_form.dart';

class BookingCreatePage extends StatelessWidget {
  const BookingCreatePage({
    super.key,
    required this.bookingApi,
  });

  final BookingApi bookingApi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: BookingForm(
          submitLabel: 'Submit Booking',
          onSubmit: (data) async {
            try {
              await bookingApi.createBooking(
                BookingCreateRequest(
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
                      'Failed to submit booking. (${error.statusCode}) ${error.body}',
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to submit booking. ${error.toString()}')),
                );
              }
            }
          },
        ),
      ),
    );
  }
}
