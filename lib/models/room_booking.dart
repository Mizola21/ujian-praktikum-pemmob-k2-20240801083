class RoomBooking {
  int id;
  String roomName;
  String bookerName;
  String notes;
  bool isBooked;
  double latitude;
  double longitude;

  RoomBooking({
    required this.id,
    required this.roomName,
    this.bookerName = '',
    this.notes = '',
    this.isBooked = false,
    this.latitude = -6.1754,
    this.longitude = 106.8272,
  });

  factory RoomBooking.fromJson(Map<String, dynamic> json) {
    return RoomBooking(
      id: json['id'] ?? 0,
      roomName: json['roomName'] ?? json['title'] ?? '',
      bookerName: json['bookerName'] ?? '',
      notes: json['notes'] ?? json['body'] ?? '',
      isBooked: json['isBooked'] ?? false,
      latitude: (json['latitude'] ?? -6.1754).toDouble(),
      longitude: (json['longitude'] ?? 106.8272).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomName': roomName,
      'bookerName': bookerName,
      'notes': notes,
      'isBooked': isBooked,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

// hitung ruang yg sudah dibooking
int hitungBooked(List<RoomBooking> daftar) {
  int total = 0;
  for (var r in daftar) {
    if (r.isBooked) total++;
  }
  return total;
}
