import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class DietScreen extends StatefulWidget {
  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen> {
  final foodCtrl = TextEditingController();
  final qtyCtrl = TextEditingController();

  // 🔥 Calories per unit
  final Map<String, int> foodCalories = {
    'rice': 130,
    'roti': 120,
    'egg': 78,
    'banana': 105,
    'apple': 95,
    'pongal':250,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Diet Tracker")),
      body: Column(
        children: [
          buildTextField(foodCtrl, "Food Name"),
          buildTextField(qtyCtrl, "Quantity", number: true),

          ElevatedButton(
            onPressed: () async {
              String food = foodCtrl.text.toLowerCase();
              int qty = int.tryParse(qtyCtrl.text) ?? 1;

              int calPerUnit = foodCalories[food] ?? 50;
              int totalCalories = calPerUnit * qty;

              await DatabaseHelper.instance.addDiet({
                'food': foodCtrl.text,
                'quantity': qty.toString(),
                'calories': totalCalories,
                'date': DateTime.now().toString(),
              });

              foodCtrl.clear();
              qtyCtrl.clear();
              setState(() {});
            },
            child: const Text("Add Diet"),
          ),

          Expanded(
            child: FutureBuilder(
              future: DatabaseHelper.instance.getDiet(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data as List<Map<String, dynamic>>;

                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(data[i]['food']),
                    subtitle: Text(
                      "Qty: ${data[i]['quantity']} | Calories: ${data[i]['calories']}",
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTextField(TextEditingController c, String label,
      {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: TextField(
        controller: c,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
