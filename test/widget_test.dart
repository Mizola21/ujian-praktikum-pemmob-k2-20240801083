import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_room_booking/l10n/app_localizations.dart';
import 'package:study_room_booking/main.dart';
import 'package:study_room_booking/models/room_booking.dart';

void main() {
  // 1. Unit Test Model RoomBooking.fromJson
  test('RoomBooking.fromJson bisa konversi json dari api', () {
    final json = {
      'id': 1,
      'title': 'Ruang Diskusi Perpus A',
      'body': 'Kapasitas 6 orang, ada papan tulis',
    };

    final room = RoomBooking.fromJson(json);

    expect(room.id, 1);
    expect(room.roomName, 'Ruang Diskusi Perpus A');
    expect(room.notes, 'Kapasitas 6 orang, ada papan tulis');
    expect(room.bookerName, '');
    expect(room.isBooked, false);
  });

  // 2. Unit Test Ringkasan Reservasi
  test('hitungBooked menghitung jumlah ruang yg isBooked == true', () {
    final daftar = [
      RoomBooking(id: 1, roomName: 'Ruang A'),
      RoomBooking(id: 2, roomName: 'Ruang B'),
      RoomBooking(id: 3, roomName: 'Ruang C'),
    ];

    expect(hitungBooked(daftar), 0);

    daftar[0].isBooked = true;
    daftar[2].isBooked = true;
    expect(hitungBooked(daftar), 2);

    // batalin salah satu
    daftar[0].isBooked = false;
    expect(hitungBooked(daftar), 1);
  });

  // 3. Widget Test AppBar #083 dan validasi form kosong
  testWidgets('AppBar menampilkan #083 dan form nama pemesan tidak boleh kosong', (tester) async {
    final dummyRooms = [
      RoomBooking(id: 1, roomName: 'Ruang A', notes: 'AC dan Wifi'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: HomePage(
          isDark: false,
          locale: const Locale('id'),
          onThemeChange: (_) {},
          onLocaleChange: (_) {},
          initialRooms: dummyRooms,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('#083'), findsOneWidget);

    await tester.tap(find.text('Ruang A'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Pesan Ruang'));
    await tester.pump();

    expect(find.text('Masukkan nama pemesan'), findsOneWidget);
  });
}
