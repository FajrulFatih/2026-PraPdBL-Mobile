import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'features/bookings/data/booking_api.dart';
import 'routes/app_routes.dart';
import 'services/api_client.dart';

void main() {
  if (kDebugMode) {
    HttpOverrides.global = _DevHttpOverrides();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();
    final bookingApi = BookingApi(apiClient);

    return MaterialApp(
      title: 'PraPdBL Mobile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.bookingList,
      onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(settings, bookingApi),
    );
  }
}

class _DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    // Debug-only: allow local self-signed certs in emulator.
    client.badCertificateCallback = (_, _, _) => true;
    return client;
  }
}
