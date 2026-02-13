import 'package:flutter/material.dart';

import '../../../../core/utils/date_time_format.dart';
import '../../data/booking_api.dart';
import '../../model/booking.dart';
import '../widgets/booking_status_badge.dart';

class BookingListPage extends StatefulWidget {
  const BookingListPage({
    super.key,
    required this.bookingApi,
  });

  final BookingApi bookingApi;

  @override
  State<BookingListPage> createState() => _BookingListPageState();
}

class _BookingListPageState extends State<BookingListPage> {
  late Future<List<Booking>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.bookingApi.fetchBookings();
  }

  Future<void> _reload() async {
    setState(() {
      _future = widget.bookingApi.fetchBookings();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final created = await Navigator.of(context).pushNamed('/bookings/new');
              if (created == true) {
                await _reload();
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Booking>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorState(onRetry: _reload);
          }
          final bookings = snapshot.data ?? [];
          if (bookings.isEmpty) {
            return const Center(child: Text('No bookings yet.'));
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Material(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  elevation: 1,
                  child: ListTile(
                    title: Text(booking.purpose.isEmpty ? 'No purpose' : booking.purpose),
                    subtitle: Text(
                      '${formatDateTime(booking.startTime)} - ${formatDateTime(booking.endTime)}',
                    ),
                    trailing: BookingStatusBadge(
                      status: booking.status,
                      statusId: booking.statusId,
                    ),
                    onTap: () async {
                      final deleted = await Navigator.of(context).pushNamed(
                        '/bookings/detail',
                        arguments: booking.id,
                      );
                      if (deleted == true) {
                        await _reload();
                      }
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Failed to load bookings.'),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
