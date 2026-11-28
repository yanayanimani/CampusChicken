import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrdersScreen extends StatelessWidget {
  final String uid;
  const OrdersScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 1,
          bottom: const TabBar(
            labelColor: Colors.red,
            indicatorColor: Colors.red,
            tabs: [
              Tab(text: "Active"),
              Tab(text: "History"),
            ],
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          // Fetch orders belonging only to this user
          stream: FirebaseFirestore.instance.collection('orders').where('userId', isEqualTo: uid).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

            final allOrders = snapshot.data!.docs.toList();
            
            // Sort orders from newest to oldest
            allOrders.sort((a, b) {
              final aTime = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
              final bTime = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
              if (aTime == null || bTime == null) return 0;
              return bTime.compareTo(aTime); 
            });
            
            // Separate into Active (Not completed) and History (Completed)
            final activeOrders = allOrders.where((doc) => (doc.data() as Map<String, dynamic>)['status'] != 'Completed').toList();
            final historyOrders = allOrders.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'Completed').toList();

            return TabBarView(
              children: [
                _buildOrderList(activeOrders, isHistory: false),
                _buildOrderList(historyOrders, isHistory: true),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrderList(List<QueryDocumentSnapshot> orders, {required bool isHistory}) {
    if (orders.isEmpty) {
      return const Center(child: Text("No orders found", style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final data = order.data() as Map<String, dynamic>;
        final List<dynamic> items = data['items'] ?? [];
        final String status = data['status'] ?? 'Pending';
        final Timestamp? createdAt = data['createdAt'];

        // Format Date manually
        String dateText = '';
        if (createdAt != null) {
          DateTime dt = createdAt.toDate();
          String ampm = dt.hour >= 12 ? 'PM' : 'AM';
          int hour12 = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
          String minute = dt.minute.toString().padLeft(2, '0');
          dateText = "${dt.month}/${dt.day}/${dt.year} at $hour12:$minute $ampm";
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ExpansionTile(
            title: Text("Total: ₱${data['total'].toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Status: $status", style: TextStyle(color: isHistory ? Colors.green : Colors.red)),
                if (dateText.isNotEmpty) 
                  Text(
                    isHistory ? "Completed on: $dateText" : "Ordered on: $dateText", 
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
              ],
            ),
            children: [
              const Divider(),
              for (var item in items)
                ListTile(
                  dense: true,
                  title: Text("${item['qty']}x ${item['name']}"),
                  subtitle: Text("Rice: ${item['rice']}"),
                  trailing: Text("₱${(item['price'] * item['qty']).toStringAsFixed(2)}"),
                ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}