import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'role_page.dart';
import 'add_plant_page.dart';
import 'view_orders_page.dart'; // 🔹 (Create later for orders list)

class NurseryHomePage extends StatelessWidget {
  final String ownerId; // Comes from login/auth flow

  // Correct constructor syntax
  const NurseryHomePage({Key? key, required this.ownerId}) : super(key: key);

  void logout(BuildContext context) async {
    await ApiService.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RolePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nursery Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          ),
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 2,
        children: [
          _buildCard(
            context,
            "Add Plants",
            Icons.add_circle,
            Colors.blue,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddPlantPage(ownerId: ownerId),
                ),
              );
            },
          ),
          _buildCard(
            context,
            "View Orders",
            Icons.list,
            Colors.orange,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ViewOrdersPage(ownerId: ownerId),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: color.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 50),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
