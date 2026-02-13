import 'package:flutter/material.dart';

import '../../data/booking_api.dart';
import '../../model/booking.dart';
import '../widgets/booking_detail_body.dart';

class BookingDetailPage extends StatefulWidget {
  const BookingDetailPage({
    super.key,
    required this.bookingApi,
    required this.bookingId,
  });

  final BookingApi bookingApi;
  final int bookingId;

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  late Future<Booking> _future;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _future = widget.bookingApi.fetchBooking(widget.bookingId);
  }

  Future<void> _deleteBooking() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete booking?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _deleting = true;
    });

    try {
      await widget.bookingApi.deleteBooking(widget.bookingId);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete booking.')),
      );
      setState(() {
        _deleting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Booking>(
      future: _future,
      builder: (context, snapshot) {
        final booking = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Booking Detail'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: booking == null
                    ? null
                    : () async {
                        final updated = await Navigator.of(context).pushNamed(
                          '/bookings/edit',
                          arguments: booking,
                        );
                        if (updated == true) {
                          setState(() {
                            _future = widget.bookingApi.fetchBooking(widget.bookingId);
                          });
                        }
                      },
              ),
              IconButton(
                icon: _deleting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_outline),
                onPressed: _deleting ? null : _deleteBooking,
              ),
            ],
          ),
          body: _buildBody(snapshot),
        );
      },
    );
  }

  Widget _buildBody(AsyncSnapshot<Booking> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return const Center(child: Text('Failed to load booking.'));
    }
    final booking = snapshot.data;
    if (booking == null) {
      return const Center(child: Text('Booking not found.'));
    }
    return BookingDetailBody(booking: booking);
  }
}
