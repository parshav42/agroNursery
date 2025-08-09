import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'order_service.dart';

class OwnerOrdersScreen extends StatefulWidget {
  const OwnerOrdersScreen({Key? key}) : super(key: key);

  @override
  State<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends State<OwnerOrdersScreen> {
  List<dynamic> orders = [];
  bool isLoading = true;
  late OrderService orderService;
  String ownerId = "";

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");
    String? id = prefs.getString("ownerId");

    if (token == null || id == null) return;

    setState(() {
      orderService = OrderService(token: "Bearer $token");
      ownerId = id;
    });

    final data = await orderService.getOrders(ownerId: id);
    setState(() {
      orders = data;
      isLoading = false;
    });
  }

  Future<void> _updateStatus(String orderId, String status) async {
    await orderService.updateOrderStatus(orderId, status);
    _loadOrders(); // Refresh list
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Owner Orders"),
        backgroundColor: Colors.green,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? const Center(child: Text("No orders found"))
              : ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: Image.network(
                          order["plantId"]["imageUrl"] ?? "",
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, _, __) => const Icon(Icons.image_not_supported),
                        ),
                        title: Text(order["plantId"]["name"]),
                        subtitle: Text(
                          "Buyer: ${order["buyerId"]["name"]}\n"
                          "Quantity: ${order["quantity"]}\n"
                          "Status: ${order["status"]}",
                        ),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            if (order["status"] == "pending") ...[
                              IconButton(
                                icon: const Icon(Icons.check, color: Colors.green),
                                onPressed: () => _updateStatus(order["_id"], "accepted"),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: () => _updateStatus(order["_id"], "rejected"),
                              ),
                            ]
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
