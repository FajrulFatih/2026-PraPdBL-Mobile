import '../../../services/api_client.dart';
import '../model/booking.dart';

class BookingApi {
  BookingApi(this._client);

  final ApiClient _client;

  Future<List<Booking>> fetchBookings({int page = 1, int pageSize = 20}) async {
    final json = await _client.getJson('/api/bookings?page=$page&pageSize=$pageSize');
    final data = json['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(Booking.fromJson)
          .toList();
    }
    return [];
  }

  Future<Booking> fetchBooking(int id) async {
    final json = await _client.getJson('/api/bookings/$id');
    return Booking.fromJson(json);
  }

  Future<Booking> createBooking(BookingCreateRequest request) async {
    final json = await _client.postJson('/api/bookings', request.toJson());
    return Booking.fromJson(json);
  }

  Future<Booking> updateBooking(int id, BookingCreateRequest request) async {
    final json = await _client.putJson('/api/bookings/$id', request.toJson());
    return Booking.fromJson(json);
  }

  Future<void> deleteBooking(int id) async {
    await _client.delete('/api/bookings/$id');
  }
}
