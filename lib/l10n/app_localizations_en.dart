// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Study Room Booking';

  @override
  String get bookRoom => 'Book Room';

  @override
  String get cancelBooking => 'Cancel Booking';

  @override
  String get bookingSummary => 'Booking Summary';

  @override
  String get bookerName => 'Booker Name';

  @override
  String get roomName => 'Room Name';

  @override
  String get notes => 'Notes';

  @override
  String get bookedRooms => 'Booked Rooms';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterBookerName => 'Enter booker name';

  @override
  String get profileSettings => 'Profile and Settings';

  @override
  String get language => 'Language';

  @override
  String get enterPortal => 'Enter Booking Portal';

  @override
  String get getLocation => 'Get Location';

  @override
  String get available => 'Available';

  @override
  String get booked => 'Booked';
}
