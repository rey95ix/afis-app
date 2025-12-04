import 'package:flutter/material.dart';
import 'tabs/inicio_tab.dart';
import 'tabs/inventario_tab.dart';
import 'tabs/ordenes_tab.dart';
import 'tabs/ordenes_ot_tab.dart';
import 'tabs/perfil_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    InicioTab(),
    InventarioTab(),
    OrdenesTab(),
    OrdenesOtTab(),
    PerfilTab(),
  ];

  // Tabs que tienen su propio Scaffold/AppBar
  static const List<int> _tabsConScaffold = [3]; // OrdenesOtTab

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tieneScaffoldPropio = _tabsConScaffold.contains(_selectedIndex);

    if (tieneScaffoldPropio) {
      // Tab con su propio Scaffold
      return Scaffold(
        body: _widgetOptions.elementAt(_selectedIndex),
        bottomNavigationBar: _buildBottomNav(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AFIS App'),
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Inicio',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory),
          label: 'Inventario',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt),
          label: 'Ordenes',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment),
          label: 'OT',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
      currentIndex: _selectedIndex,
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Colors.grey,
      onTap: _onItemTapped,
      type: BottomNavigationBarType.fixed,
    );
  }
}
