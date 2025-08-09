import 'dart:convert';
import 'package:http/http.dart' as http;

class OrderService {
  final String baseUrl = "http://YOUR_BACKEND_URL/api/orders"; // Change to your server

  final String token; // Pass JWT from login
  OrderService({required this.token});

  // ✅ Place an order
  Future<Map<String, dynamic>> placeOrder(String plantId, int quantity) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        "Content-Type": "application/json",
        "Authorization": token,
      },
      body: jsonEncode({
        "plantId": plantId,
        "quantity": quantity,
      }),
    );

    return jsonDecode(response.body);
  }

  // ✅ Get orders for owner or buyer
  Future<List<dynamic>> getOrders({String? ownerId, String? buyerId}) async {
    String url = baseUrl;
    if (ownerId != null) {
      url += "?ownerId=$ownerId";
    } else if (buyerId != null) {
      url += "?buyerId=$buyerId";
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        "Authorization": token,
      },
    );

    return jsonDecode(response.body);
  }

  // ✅ Update order status
  Future<Map<String, dynamic>> updateOrderStatus(String orderId, String status) async {
    final response = await http.put(
      Uri.parse("$baseUrl/status/$orderId"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": token,
      },
      body: jsonEncode({"status": status}),
    );

    return jsonDecode(response.body);
  }
}
