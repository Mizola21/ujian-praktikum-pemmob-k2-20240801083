import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'models/room_booking.dart';
import 'services/booking_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;
  Locale locale = const Locale('id');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(
        colorSchemeSeed: Colors.orange,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.orange,
        brightness: Brightness.dark,
      ),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: SplashScreen(
        isDark: isDark,
        locale: locale,
        onThemeChange: (val) => setState(() => isDark = val),
        onLocaleChange: (loc) => setState(() => locale = loc),
      ),
    );
  }
}

// halaman 1: splash
class SplashScreen extends StatelessWidget {
  final bool isDark;
  final Locale locale;
  final ValueChanged<bool> onThemeChange;
  final ValueChanged<Locale> onLocaleChange;

  const SplashScreen({
    super.key,
    required this.isDark,
    required this.locale,
    required this.onThemeChange,
    required this.onLocaleChange,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.appTitle),
            const Text('Muhammad Amizola Rahmandani'),
            const Text('20240801083'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HomePage(
                      isDark: isDark,
                      locale: locale,
                      onThemeChange: onThemeChange,
                      onLocaleChange: onLocaleChange,
                    ),
                  ),
                );
              },
              child: Text(l10n.enterPortal),
            ),
          ],
        ),
      ),
    );
  }
}

// halaman utama pakai drawer (halaman 2, 4, 5)
class HomePage extends StatefulWidget {
  final bool isDark;
  final Locale locale;
  final ValueChanged<bool> onThemeChange;
  final ValueChanged<Locale> onLocaleChange;
  final List<RoomBooking>? initialRooms;

  const HomePage({
    super.key,
    required this.isDark,
    required this.locale,
    required this.onThemeChange,
    required this.onLocaleChange,
    this.initialRooms,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int menuIndex = 0;
  bool loading = true;
  List<RoomBooking> rooms = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (widget.initialRooms != null) {
      setState(() {
        rooms = widget.initialRooms!;
        loading = false;
      });
      return;
    }

    setState(() => loading = true);
    var data = await BookingService.loadLocal();
    if (data.isEmpty) {
      try {
        data = await BookingService.getInitialRooms();
        await BookingService.saveLocal(data);
      } catch (e) {
        data = [];
      }
    }
    if (mounted) {
      setState(() {
        rooms = data;
        loading = false;
      });
    }
  }

  Future<void> batalReservasi(RoomBooking room) async {
    setState(() => loading = true);
    try {
      await BookingService.deleteBooking(room.id);
    } catch (_) {}
    room.isBooked = false;
    room.bookerName = '';
    await BookingService.saveLocal(rooms);
    if (!mounted) return;
    setState(() => loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppLocalizations.of(context)!.cancelBooking}: ${room.roomName}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkNow = Theme.of(context).brightness == Brightness.dark;
    final judulHalaman = [l10n.appTitle, l10n.bookingSummary, l10n.profileSettings];

    return Scaffold(
      appBar: AppBar(
        title: Text('#083 | ${judulHalaman[menuIndex]}'),
        actions: [
          Tooltip(
            message: l10n.darkMode,
            child: Switch(
              value: isDarkNow,
              onChanged: widget.onThemeChange,
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('Muhammad Amizola Rahmandani'),
                  Text('20240801083'),
                ],
              ),
            ),
            ListTile(
              title: Text(l10n.appTitle),
              onTap: () {
                setState(() => menuIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text(l10n.bookingSummary),
              onTap: () {
                setState(() => menuIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text(l10n.profileSettings),
              onTap: () {
                setState(() => menuIndex = 2);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : menuIndex == 0
              ? halamanDaftarRuang(l10n)
              : menuIndex == 1
                  ? halamanRingkasan(l10n)
                  : halamanProfil(l10n),
    );
  }

  // halaman 2: daftar ruang (gridview 2 kolom)
  Widget halamanDaftarRuang(AppLocalizations l10n) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: rooms.length,
      itemBuilder: (context, index) {
        final r = rooms[index];
        return Card(
          child: InkWell(
            onTap: () async {
              final hasil = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => RoomDetailPage(room: r)),
              );
              if (hasil == true) {
                await BookingService.saveLocal(rooms);
                setState(() {});
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.roomName, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text(r.isBooked ? '${l10n.booked}: ${r.bookerName}' : l10n.available),
                  const Spacer(),
                  if (r.isBooked)
                    TextButton(
                      onPressed: () => batalReservasi(r),
                      child: Text(l10n.cancelBooking),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // halaman 4: ringkasan reservasi aktif
  Widget halamanRingkasan(AppLocalizations l10n) {
    final aktif = rooms.where((r) => r.isBooked).toList();
    if (aktif.isEmpty) {
      return Center(child: Text('${l10n.bookedRooms}: 0'));
    }
    return ListView.builder(
      itemCount: aktif.length,
      itemBuilder: (context, index) {
        final r = aktif[index];
        return ListTile(
          title: Text(r.roomName),
          subtitle: Text(
            '${l10n.bookerName}: ${r.bookerName}\n${l10n.location}: ${r.latitude.toStringAsFixed(4)}, ${r.longitude.toStringAsFixed(4)}',
          ),
          isThreeLine: true,
          trailing: TextButton(
            onPressed: () => batalReservasi(r),
            child: Text(l10n.cancelBooking),
          ),
        );
      },
    );
  }

  // halaman 5: profil dan pengaturan
  Widget halamanProfil(AppLocalizations l10n) {
    final currentLocale = Locale(Localizations.localeOf(context).languageCode);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Muhammad Amizola Rahmandani'),
          const Text('NIM: 20240801083'),
          const SizedBox(height: 16),
          Text('${l10n.bookedRooms}: ${hitungBooked(rooms)}'),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('${l10n.language}: '),
              DropdownButton<Locale>(
                value: currentLocale,
                items: const [
                  DropdownMenuItem(value: Locale('id'), child: Text('Indonesia')),
                  DropdownMenuItem(value: Locale('en'), child: Text('English')),
                ],
                onChanged: (val) {
                  if (val != null) widget.onLocaleChange(val);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// halaman 3: detail ruang dan form reservasi
class RoomDetailPage extends StatefulWidget {
  final RoomBooking room;

  const RoomDetailPage({super.key, required this.room});

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<RoomDetailPage> {
  final formKey = GlobalKey<FormState>();
  final namaController = TextEditingController();
  double lat = BookingService.kampusLat;
  double lng = BookingService.kampusLng;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    namaController.text = widget.room.bookerName;
    lat = widget.room.latitude;
    lng = widget.room.longitude;
  }

  Future<void> ambilKoordinat() async {
    setState(() => loading = true);
    final pos = await BookingService.getLokasi();
    if (mounted) {
      setState(() {
        lat = pos[0];
        lng = pos[1];
        loading = false;
      });
    }
  }

  Future<void> pesanRuang() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);

    final pos = await BookingService.getLokasi();
    widget.room.bookerName = namaController.text.trim();
    widget.room.isBooked = true;
    widget.room.latitude = pos[0];
    widget.room.longitude = pos[1];

    try {
      await BookingService.postBooking(widget.room);
    } catch (_) {}

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppLocalizations.of(context)!.bookRoom} berhasil')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text('#083 | ${l10n.bookRoom}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              Text('${l10n.roomName}: ${widget.room.roomName}'),
              const SizedBox(height: 8),
              Text('${l10n.notes}: ${widget.room.notes}'),
              const SizedBox(height: 16),
              TextFormField(
                controller: namaController,
                decoration: InputDecoration(labelText: l10n.bookerName),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.enterBookerName;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Text('${l10n.location}: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}'),
              TextButton(
                onPressed: loading ? null : ambilKoordinat,
                child: Text(l10n.getLocation),
              ),
              const SizedBox(height: 12),
              loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: pesanRuang,
                      child: Text(l10n.bookRoom),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
