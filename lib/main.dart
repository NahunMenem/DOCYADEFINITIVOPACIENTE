import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// 📌 Screens existentes
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

// 📌 Nuevas screens
import 'screens/solicitud_medico_screen.dart';
import 'screens/MedicoEnCaminoScreen.dart'; // 👈 asegúrate de importar tu screen
// 🔔 Notificaciones
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/chat_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/solicitud_medico_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(); // 👈 importante en background
  if (message.data["tipo"] == "nuevo_mensaje") {
    print("📩 Mensaje en background (paciente): ${message.data}");
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // 👈 Inicializamos Firebase
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const DocYaApp());
}

class DocYaApp extends StatefulWidget {
  const DocYaApp({super.key});

  @override
  State<DocYaApp> createState() => _DocYaAppState();
}

class _DocYaAppState extends State<DocYaApp> {
  bool darkMode = true;

  @override
  void initState() {
    super.initState();
    _requestNotificationPermissions(); // 👈 pide permisos iOS
    _setupPushHandlersPaciente();
  }

  // 🔔 Pedir permisos en iOS
  void _requestNotificationPermissions() async {
    NotificationSettings settings =
        await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print("🔔 Permisos: ${settings.authorizationStatus}");
  }

  void _setupPushHandlersPaciente() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.data["tipo"] == "nuevo_mensaje") {
        final consultaId = int.tryParse(message.data["consulta_id"] ?? "0");
        if (consultaId != null && consultaId > 0) {
          ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
            SnackBar(content: Text("💬 Nuevo mensaje en la consulta $consultaId")),
          );
        }
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data["tipo"] == "nuevo_mensaje") {
        final consultaId = int.tryParse(message.data["consulta_id"] ?? "0");
        final remitenteId = message.data["remitente_id"] ?? "";
        if (consultaId != null && consultaId > 0) {
          navigatorKey.currentState!.push(
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                consultaId: consultaId,
                remitenteTipo: "paciente",
                remitenteId: remitenteId,
              ),
            ),
          );
        }
      }
    });
  }

  // 🔹 Tema claro
  final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF14B8A6),
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF14B8A6)),
    scaffoldBackgroundColor: Colors.white,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black87),
      bodyMedium: TextStyle(color: Colors.black54),
    ),
  );

  // 🔹 Tema oscuro
  final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF14B8A6),
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'DocYa',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', ''),
        Locale('en', ''),
      ],
      initialRoute: "/login",
      routes: {
        "/login": (context) => const LoginScreen(),
        "/home": (context) => HomeScreen(
              nombreUsuario: null,
              userId: null,
              onToggleTheme: () {
                setState(() {
                  darkMode = !darkMode;
                });
              },
            ),
        "/solicitud": (context) => const SolicitudMedicoScreen(
              direccion: "Av. Santa Fe 1234, Palermo",
              ubicacion: LatLng(-34.6037, -58.3816),
            ),
        "/medico_en_camino": (context) => MedicoEnCaminoScreen(
              direccion: "Av. Rivadavia 1234",
              ubicacionPaciente: const LatLng(-34.6037, -58.3816),
              motivo: "Dolor de cabeza",
              medicoId: 1,
              nombreMedico: "Dr. Juan Pérez",
              matricula: "MP12345",
              consultaId: 10,
              pacienteUuid: "1",
            ),
      },
    );
  }
}
