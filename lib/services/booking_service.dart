import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/room_booking.dart';

class BookingService {
  static const String apiUrl = 'https://jsonplaceholder.typicode.com/posts';
  static const double kampusLat = -6.1754;
  static const double kampusLng = 106.8272;

  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/room_bookings.json');
  }

  static Future<List<RoomBooking>> loadLocal() async {
    if (kIsWeb) return [];
    try {
      final file = await _getFile();
      if (!await file.exists()) return [];
      final isi = await file.readAsString();
      final List list = jsonDecode(isi);
      return list.map((e) => RoomBooking.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveLocal(List<RoomBooking> rooms) async {
    if (kIsWeb) return;
    try {
      final file = await _getFile();
      final jsonList = rooms.map((r) => r.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (e) {
      // biarin kalau gagal tulis di web/test
    }
  }

  static Future<List<RoomBooking>> getInitialRooms() async {
    final response = await http.get(Uri.parse('$apiUrl?_limit=5'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => RoomBooking.fromJson(item)).toList();
    }
    throw Exception('Gagal load data dari API');
  }

  static Future<void> postBooking(RoomBooking room) async {
    await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'roomName': '[20240801083] ${room.roomName}',
        'bookerName': room.bookerName,
        'notes': room.notes,
        'isBooked': true,
        'latitude': room.latitude,
        'longitude': room.longitude,
        'userId': 1,
      }),
    );
  }

  static Future<void> deleteBooking(int id) async {
    await http.delete(Uri.parse('$apiUrl/$id'));
  }

  static Future<List<double>> getLokasi() async {
    try {
      bool aktif = await Geolocator.isLocationServiceEnabled();
      if (!aktif) return [kampusLat, kampusLng];

      LocationPermission izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        return [kampusLat, kampusLng];
      }

      final posisi = await Geolocator.getCurrentPosition();
      return [posisi.latitude, posisi.longitude];
    } catch (e) {
      return [kampusLat, kampusLng];
    }
  }
}
