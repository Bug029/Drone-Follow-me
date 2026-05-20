import 'dart:async';
import 'dart:io' show Platform; // Pour Platform.isAndroid / Platform.isIOS
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/follow_me_provider.dart';
import 'providers/telemetry_provider.dart';
import 'providers/console_provider.dart';
import 'screens/follow_me_screen.dart';
import 'screens/telemetry_screen.dart';
import 'screens/console_screen.dart';
import 'screens/serial_telemetry_screen.dart';
import 'screens/raspberry_pi_screen.dart';
import 'screens/settings_screen.dart';
import 'services/gps_service.dart';
import 'services/http_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Service de fond uniquement sur Android ou iOS (pas le web ni Windows)
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await initializeService();
  }

  runApp(const DroneFollowMeApp());
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: true,
    ),
    iosConfiguration: IosConfiguration(),
  );
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  final gpsService = GpsService();
  final httpService = HttpService();
  final prefs = await SharedPreferences.getInstance();
  String fileName = prefs.getString('fileName') ?? 'flutter_group1.txt';

  Timer? timer;
  timer = Timer.periodic(const Duration(seconds: 1), (_) async {
    final pos = await gpsService.getPosition();
    if (pos != null) {
      await httpService.sendLocation(
        fileName: fileName,
        lat: pos.latitude.toString(),
        lon: pos.longitude.toString(),
        action: 'Go',
      );
    }
  });

  service.on('stop').listen((event) {
    timer?.cancel();
    service.stopSelf();
  });
}

class DroneFollowMeApp extends StatelessWidget {
  const DroneFollowMeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FollowMeProvider()),
        ChangeNotifierProvider(create: (_) => TelemetryProvider()),
        ChangeNotifierProvider(create: (_) => ConsoleProvider()),
      ],
      child: MaterialApp(
        title: 'Drone Follow Me',
        theme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF1E1E2C),
          scaffoldBackgroundColor: const Color(0xFF12121A),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF2196F3),
            secondary: Color(0xFFFF9800),
            surface: Color(0xFF1E1E2C),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1E1E2C),
            elevation: 0,
            centerTitle: true,
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF1E1E2C),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 4,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            ),
          ),
          textTheme: const TextTheme(
            headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            bodyLarge: TextStyle(fontSize: 16),
          ),
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = const [
    FollowMeScreen(),
    TelemetryScreen(),
    ConsoleScreen(),
    SerialTelemetryScreen(),
    RaspberryPiScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.navigation), label: 'Follow Me'),
          NavigationDestination(icon: Icon(Icons.sensors), label: 'Télémétrie'),
          NavigationDestination(icon: Icon(Icons.terminal), label: 'Console'),
          NavigationDestination(icon: Icon(Icons.usb), label: 'Série'),
          NavigationDestination(icon: Icon(Icons.developer_board), label: 'RPi'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Paramètres'),
        ],
      ),
    );
  }
}