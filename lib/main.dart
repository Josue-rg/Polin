import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/login_screen.dart';
import 'screens/operation_screen.dart';
import 'database/database_helper.dart';
import 'models/turno.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    // En web la base de datos se persiste en IndexedDB mediante
    // sqflite_common_ffi_web (requiere web/sqlite3.wasm y web/sqflite_sw.js).
    databaseFactory = databaseFactoryFfiWeb;
  }
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = true;
  Turno? _turnoActivo;

  @override
  void initState() {
    super.initState();
    _checkTurnoActivo();
  }

  Future<void> _checkTurnoActivo() async {
    try {
      final turno = await _dbHelper.getTurnoActivo();
      if (mounted) {
        setState(() {
          _turnoActivo = turno;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Polin - Control de Tiempos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFEEEEEE),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A90E2)),
        useMaterial3: true,
      ),
      home: _isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _turnoActivo != null
          ? OperationScreen(turnoActivo: _turnoActivo!)
          : const LoginScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == '/') {
          return MaterialPageRoute(builder: (context) => const LoginScreen());
        }
        return null;
      },
    );
  }
}
