import 'package:flutter/material.dart';

import '../features/bookings/data/booking_api.dart';
import '../features/bookings/model/booking.dart';
import '../features/bookings/presentation/pages/booking_create_page.dart';
import '../features/bookings/presentation/pages/booking_detail_page.dart';
import '../features/bookings/presentation/pages/booking_edit_page.dart';
import '../features/bookings/presentation/pages/booking_list_page.dart';

class AppRoutes {
  static const String bookingList = '/';
  static const String bookingDetail = '/bookings/detail';
  static const String bookingCreate = '/bookings/new';
  static const String bookingEdit = '/bookings/edit';

  static Route<dynamic> onGenerateRoute(RouteSettings settings, BookingApi bookingApi) {
    switch (settings.name) {
      case bookingList:
        return MaterialPageRoute(
          builder: (_) => BookingListPage(bookingApi: bookingApi),
        );
      case bookingDetail:
        final bookingId = settings.arguments as int?;
        if (bookingId == null) {
          return _errorRoute('Missing booking ID');
        }
        return MaterialPageRoute(
          builder: (_) => BookingDetailPage(
            bookingApi: bookingApi,
            bookingId: bookingId,
          ),
        );
      case bookingCreate:
        return MaterialPageRoute(
          builder: (_) => BookingCreatePage(bookingApi: bookingApi),
        );
      case bookingEdit:
        final booking = settings.arguments;
        if (booking is! Booking) {
          return _errorRoute('Missing booking data');
        }
        return MaterialPageRoute(
          builder: (_) => BookingEditPage(
            bookingApi: bookingApi,
            booking: booking,
          ),
        );
      default:
        return _errorRoute('Route not found');
    }
  }

  static MaterialPageRoute _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Navigation Error')),
        body: Center(child: Text(message)),
      ),
    );
  }
}
