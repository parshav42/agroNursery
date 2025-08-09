import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/Plant.dart';  // Define Plant model with id, name, price, stock etc.

class PlaceOrderPage extends StatefulWidget {
  final String buyerId; // from login
  const PlaceOrderPage({super.key, required this.buyerId});

  @override
  State<PlaceOrderPage> createState() => _PlaceOrderPageState();
}

class _PlaceOrderPageState extends State<PlaceOrderPage> {
  List<Plant> plants = [];
  Plant? selectedPlant;
  int quantity = 1;
  bool loading = true;
  String message = '';

  @override
  void initState() {
    super.initState();
    fetchPlants();
  }

  Future<void> fetchPlants() async {
    try {
      final data = await ApiService.getPlants(); // You will create this method
      setState(() {
        plants = data.map<Plant>((p) => Plant.fromJson(p)).toList();
        loading = false;
      });
    } catch (e) {
      setState(() {
        message = 'Failed to load plants';
        loading = false;
      });
    }
  }

  void placeOrder() async {
    if (selectedPlant == null) return;
    setState(() {
      message = '';
    });

    try {
      final response = await ApiService.placeOrder(selectedPlant!.id, quantity);
      if (response['message'] != null) {
        setState(() {
          message = response['message'];
        });
      }
    } catch (e) {
      setState(() {
        message = 'Failed to place order';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Place Order")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButton<Plant>(
              hint: const Text("Select Plant"),
              value: selectedPlant,
              isExpanded: true,
              items: plants.map((plant) {
                return DropdownMenuItem(
                  value: plant,
                  child: Text("${plant.name} (Stock: ${plant.stock})"),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedPlant = val;
                  quantity = 1;
                });
              },
            ),
            if (selectedPlant != null) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text("Quantity: "),
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: quantity > 1
                        ? () => setState(() => quantity--)
                        : null,
                  ),
                  Text(quantity.toString()),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: quantity < selectedPlant!.stock
                        ? () => setState(() => quantity++)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: placeOrder,
                child: const Text("Place Order"),
              ),
            ],
            const SizedBox(height: 20),
            Text(message, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
