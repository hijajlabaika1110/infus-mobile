import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../login.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  Future<void> _refreshData() async {
    // Simulate a network request or data loading
    await Future.delayed(const Duration(seconds: 1));
    // In a real application, you would update your state here
    print("Data Refreshed!"); // For demonstration
  }

  void _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 100, // Adjusted height for the app bar
        backgroundColor: Colors.blue, // Solid blue background
        title: Row(
          children: [
            // Circle avatar with 'H'
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.green, // Green background for 'H'
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Center(
                    child: Text(
                      'H',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                    ),
                    child: Icon(
                      Icons.edit,
                      color: Colors.blue.shade700,
                      size: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            const Text(
              'Hijaj La Baika',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        elevation: 0, // Remove shadow
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF007bff), // Blue refresh indicator
        child: SingleChildScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(), // Allow scrolling even if content is small
          child: Column(
            children: [
              // List of Menu Items
              _buildMenuItem(
                context,
                icon: Icons.person_outline,
                iconColor: Colors.blue[700]!,
                title: 'Profil Saya',
                subtitle: 'Nama, No. Handphone, Email',
              ),
              _buildMenuItem(
                context,
                icon: Icons.logout, // Changed icon to logout for clarity
                iconColor: Colors.red[700]!, // Red color for logout
                title: 'Logout',
                subtitle: 'Logout dari akun ini', // More descriptive subtitle
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext dialogContext) {
                      return AlertDialog(
                        title: const Text('Konfirmasi Logout'),
                        content: const Text('Apakah Anda yakin ingin logout?'),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () {
                              Navigator.of(
                                dialogContext,
                              ).pop(); // Dismiss dialog
                            },
                            child: const Text('Tidak'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(
                                dialogContext,
                              ).pop(); // Dismiss dialog first
                              _logout(context); // Call the logout function
                            },
                            child: const Text('Ya'),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      // bottomNavigationBar is removed as requested
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation:
          0, // No elevation for these cards to make them look like list tiles
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1), // Light background for icon
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 18,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
