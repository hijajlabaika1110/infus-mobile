import 'package:flutter/material.dart';
import 'login.dart';
import 'home/sesi_infus.dart';
import 'home/setting.dart';
import 'home/aktivitas.dart';
import 'home/history.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const SesiInfus(),
    const AktivitasPage(),
    const HistoryPage(),
    const SettingPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      if (index == 2) {
        _scanCamera();
      } else {
        if (index == 0)
          _selectedIndex = 0; // Home
        else if (index == 1)
          _selectedIndex = 1; // Aktivitas
        else if (index == 3)
          _selectedIndex = 2; // History
        else if (index == 4)
          _selectedIndex = 3; // Setting
      }
    });
  }

  void _logout(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _scanCamera() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Scan Kamera'),
          content: const Text('Fungsi scan kamera akan ditambahkan di sini.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Klinik Hayatul Barkah',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.lightBlue[400],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _selectedIndex < _pages.length
          ? _pages[_selectedIndex]
          : const Center(
              child: Text('Halaman Tidak Ditemukan'),
            ), // Added safety check
      floatingActionButton: FloatingActionButton(
        onPressed: _scanCamera,
        backgroundColor: Colors.lightBlueAccent,
        shape: const CircleBorder(),
        elevation: 8,
        child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.lightBlue[400],
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        elevation: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _buildNavItem(0, Icons.home, 'Home'),
            _buildNavItem(1, Icons.local_activity, 'Aktivitas'),
            const SizedBox(width: 48), // Placeholder for the FAB
            _buildNavItem(
              3,
              Icons.history,
              'History',
            ), // Changed index to 3 for bottom nav bar
            _buildNavItem(
              4,
              Icons.settings,
              'Setting',
            ), // Changed index to 4 for bottom nav bar
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int navBarIndex, IconData icon, String label) {
    // Map navBarIndex to _pages list index
    int pageIndex;
    if (navBarIndex == 0) {
      // Home
      pageIndex = 0;
    } else if (navBarIndex == 1) {
      // Aktivitas
      pageIndex = 1;
    } else if (navBarIndex == 3) {
      // History (in bottom nav bar)
      pageIndex = 2; // Corresponds to _pages[2]
    } else if (navBarIndex == 4) {
      // Setting (in bottom nav bar)
      pageIndex = 3; // Corresponds to _pages[3]
    } else {
      pageIndex = -1; // Should not happen with current setup
    }

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onItemTapped(
            navBarIndex,
          ), // Pass the navBarIndex to _onItemTapped
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 7.0,
            ), // **FIX HERE: Reduced to 7.0**
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: _selectedIndex == pageIndex
                      ? Colors.white
                      : Colors.blue[100],
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: _selectedIndex == pageIndex
                        ? Colors.white
                        : Colors.blue[100],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
