import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "http://10.0.2.2:5000/api"; // Android Emulator

  // ---------------- AUTH ----------------
  static Future<Map<String, dynamic>> signup(
      String name, String phone, String password, String role) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/signup"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "phone": phone,
        "password": password,
        "role": role
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> login(
      String phone, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "phone": phone,
        "password": password,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['token'] != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", data['token']);
      await prefs.setString("role", data['role']);
      await prefs.setString("name", data['name']);
      await prefs.setString("ownerId", data['ownerId']); // save ownerId
    }
    return data;
  }

  static Future<bool> isLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("token") != null;
  }

  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ---------------- PLANTS ----------------
  static Future<Map<String, dynamic>> addPlant({
    required String name,
    required String price,
    String description = "",
    required String ownerId,
    String? imagePath,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/plants/add"),
    );

    request.headers["Authorization"] = "Bearer $token";
    request.fields["name"] = name;
    request.fields["price"] = price;
    request.fields["description"] = description;
    request.fields["ownerId"] = ownerId;

    if (imagePath != null) {
      request.files.add(await http.MultipartFile.fromPath("image", imagePath));
    }

    var response = await request.send();
    var responseData = await http.Response.fromStream(response);

    return jsonDecode(responseData.body);
  }

  static Future<List<dynamic>> getPlants() async {
    final response = await http.get(
      Uri.parse("$baseUrl/plants"),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load plants");
    }
  }

  // ---------------- ORDERS ----------------
  static Future<List<dynamic>> getOrders(String ownerId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("$baseUrl/orders?ownerId=$ownerId"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to fetch orders");
    }
  }

  static Future<Map<String, dynamic>> placeOrder(String plantId, int quantity) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    final response = await http.post(
      Uri.parse("$baseUrl/orders"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "plantId": plantId,
        "quantity": quantity,
      }),
    );

    return jsonDecode(response.body);
  }
}

