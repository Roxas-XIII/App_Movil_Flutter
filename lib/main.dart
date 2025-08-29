import 'dart:io';
import 'package:flutter/material.dart';
import 'contador_page.dart';
import 'personajes_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100], // Fondo general
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue[800],
          elevation: 4,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Colors.blue[800],
          unselectedItemColor: Colors.grey,
          elevation: 8,
          selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[700],
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        textTheme: TextTheme(
          bodyMedium: TextStyle(fontSize: 16, color: Colors.black87),
        ),
      ),
      home: HomeScreen(),
    );
  }
}

// HomeScreen con BottomNavigationBar y diseño moderno
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Lista de pantallas
  final List<Widget> _pages = [
    ContadorPage(),
    PersonajesPage(), 
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // 🔹 Función para mostrar confirmación antes de salir
  Future<void> _confirmarSalida(BuildContext context) async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Cerrar aplicación"),
        content: Text("¿Seguro que deseas salir de la app?"),
        actions: [
          TextButton(
            child: Text("Cancelar"),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          ElevatedButton(
            child: Text("Salir"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (salir == true) {
      exit(0); // 👈 Cierra por completo la app
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar dinámico según la pantalla
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? 'Contador de tiempo' : 'Personajes',
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.exit_to_app),
            onPressed: () => _confirmarSalida(context),
          ),
        ],
      ),

      // Muestra la pantalla seleccionada con padding
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _pages[_selectedIndex],
      ),

      // Barra de navegación inferior con diseño moderno
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.timer, size: 28),
            label: 'Contador',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people, size: 28),
            label: 'Personajes',
          ),
        ],
      ),
    );
  }
}
