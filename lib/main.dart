import 'package:flutter/material.dart';
import 'pages/role_page.dart';
import 'pages/farmer_home.dart';
import 'pages/nursery_home.dart';
import 'package:http_parser/http_parser.dart';

import 'services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';



void main() {
  runApp(const AgroNurseryApp());
}

class AgroNurseryApp extends StatelessWidget {
  const AgroNurseryApp({super.key});

  Future<Widget> checkLogin() async {
    bool loggedIn = await ApiService.isLoggedIn();
    if (!loggedIn) return const RolePage();

    // Get role from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    String role = prefs.getString("role") ?? "";
    if (role == "Farmer") return const FarmerHomePage();
    return const NurseryHomePage(ownerId: 'exampleOwnerId123');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroNursery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      home: FutureBuilder<Widget>(
        future: checkLogin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return snapshot.data!;
        },
      ),
    );
  }
}
