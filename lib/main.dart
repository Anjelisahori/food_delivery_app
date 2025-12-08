import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io' show Platform; // NUEVA: Para verificar la plataforma
import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // NUEVA: Para inicializar sqflite en desktop
import 'providers/food_provider.dart';
import 'screens/home_screen.dart';

// SOLUCIÓN: Función para inicializar sqflite en plataformas de escritorio
void _initSqfliteForDesktop() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    // Inicializar el FFI y asignar la factoría de bases de datos
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

void main() {
  // Inicializa Flutter si es necesario (es buena práctica al llamar código nativo o plugins)
  WidgetsFlutterBinding.ensureInitialized();
  
  // Llamar a la inicialización de sqflite antes de correr la app
  _initSqfliteForDesktop();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => FoodProvider(),
      child: MaterialApp(
        title: 'App de Entrega de Comida', // Título traducido
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.pink,
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const HomeScreen(),
      ),
    );
  }
}