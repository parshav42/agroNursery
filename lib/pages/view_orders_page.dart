import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ViewOrdersPage extends StatefulWidget {
  final String ownerId;

  const ViewOrdersPage({super.key, required this.ownerId});

  @override
  State<ViewOrdersPage> createState() => _ViewOrdersPageState();
}

class _ViewOrdersPageState extends State<ViewOrdersPage> {
  bool isLoading = true;
  List<dynamic> orders = [];
  String? error;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      final data = await ApiService.getOrders(widget.ownerId); 
      // 🔹 Implement this in your ApiService to call `/api/orders?ownerId=...`
      setState(() {
        orders = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Orders"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text("❌ Error: $error"))
              : orders.isEmpty
                  ? const Center(child: Text("No orders found"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            title: Text(
                              order['plantName'] ?? "Unknown Plant",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "Quantity: ${order['quantity'] ?? 0}\n"
                              "Customer: ${order['customerName'] ?? 'N/A'}",
                            ),
                            trailing: Text(
                              "\$${order['totalPrice'] ?? 0}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
