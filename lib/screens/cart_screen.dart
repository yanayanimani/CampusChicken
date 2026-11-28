import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CartScreen extends StatelessWidget {
  final String uid;
  const CartScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('cart').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final cartItems = snapshot.data!.docs;
          if (cartItems.isEmpty) return const Center(child: Text("Your cart is empty"));

          double total = 0;
          for (var doc in cartItems) {
            total += (doc['price'] * doc['qty']);
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return Card(
                      child: ListTile(
                        leading: Image.asset(
                          item['img'], width: 50, height: 50, fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, color: Colors.grey),
                        ),
                        title: Text("${item['qty']}x ${item['name']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Rice: ${item['rice']}\n₱${(item['price'] * item['qty']).toStringAsFixed(2)}"),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editCartItem(context, item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                item.reference.delete();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.white,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Total:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text("₱${total.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        onPressed: () async {
                          if (cartItems.isEmpty) return;

                          // Send to orders collection
                          List<Map<String, dynamic>> orderData = [];
                          for (var doc in cartItems) {
                            orderData.add({
                              'name': doc['name'],
                              'rice': doc['rice'],
                              'qty': doc['qty'],
                              'price': doc['price'],
                            });
                          }

                          await FirebaseFirestore.instance.collection('orders').add({
                            'userId': uid,
                            'items': orderData,
                            'total': total,
                            'status': 'Pending',
                            'createdAt': FieldValue.serverTimestamp(),
                          });

                          // Clear cart
                          for (var doc in cartItems) {
                            await doc.reference.delete();
                          }

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed successfully!')));
                          }
                        },
                        child: const Text("CONFIRM ORDER", style: TextStyle(color: Colors.white)),
                      ),
                    )
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }

  void _editCartItem(BuildContext context, QueryDocumentSnapshot item) {
    String rice = item['rice'];
    int qty = item['qty'];

    showDialog(
      context: context,
      builder: (alertContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text("Edit ${item['name']}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: rice,
                isExpanded: true,
                items: ['Plain Rice', 'Java Rice'].map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
                onChanged: (newValue) {
                  setDialogState(() { rice = newValue!; });
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(icon: const Icon(Icons.remove_circle, color: Colors.red), onPressed: () { if (qty > 1) setDialogState(() => qty--); }),
                  Text('$qty', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.add_circle, color: Colors.red), onPressed: () => setDialogState(() => qty++)),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(alertContext), child: const Text("Cancel")),
            TextButton(
              onPressed: () {
                item.reference.update({'rice': rice, 'qty': qty});
                Navigator.pop(alertContext);
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}