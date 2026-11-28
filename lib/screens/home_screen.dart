import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_item.dart';

class HomeScreen extends StatefulWidget {
  final String uid;
  const HomeScreen({super.key, required this.uid});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _initMenu();
  }

  Future<void> _initMenu() async {
    final db = FirebaseFirestore.instance.collection('menu');
    final snap = await db.get();

    if (snap.docs.isEmpty) {
      final items = [
        {'name': '#1 Chicken Meal', 'desc': 'Signature crispy chicken w/ gravy.', 'price': 75.0, 'category': 'Chicken', 'img': 'assets/images/chicken1.jpg'},
        {'name': '#2 2pcs. Chicken Meal', 'desc': 'Double crispy fried chicken.', 'price': 125.0, 'category': 'Chicken', 'img': 'assets/images/chicken2.jpg'},
        {'name': '#3 Chicken BBQ', 'desc': 'Sweet and smoky grilled chicken.', 'price': 80.0, 'category': 'Chicken', 'img': 'assets/images/chicken3.jpg'},
        {'name': '#4 Chicken Sriracha', 'desc': 'Fiery sriracha glazed chicken.', 'price': 80.0, 'category': 'Chicken', 'img': 'assets/images/chicken4.jpg'},
        {'name': '#5 Hungarian Sausage', 'desc': 'Spiced grilled Hungarian sausage.', 'price': 70.0, 'category': 'Sausage', 'img': 'assets/images/sausage1.jpg'},
        {'name': '#6 Cheese Sausage', 'desc': 'Savory sausage filled with cheese.', 'price': 75.0, 'category': 'Sausage', 'img': 'assets/images/sausage2.jpg'},
      ];
      for (var i in items) {
        await db.add(i);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search food...',
                prefixIcon: const Icon(Icons.search, color: Colors.red),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['All', 'Chicken', 'Sausage'].map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      selectedColor: Colors.red.shade100,
                      onSelected: (bool selected) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('menu').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  var items = snapshot.data!.docs.map((d) {
                    final data = d.data() as Map<String, dynamic>;
                    return FoodItem(
                      id: d.id,
                      name: data['name'] ?? '',
                      desc: data['desc'] ?? '',
                      price: (data['price'] ?? 0).toDouble(),
                      category: data['category'] ?? '',
                      img: data['img'] ?? '',
                    );
                  }).toList();

                  items.sort((a, b) => a.name.compareTo(b.name));

                  items = items.where((item) {
                    final matchesSearch = item.name.toLowerCase().contains(_searchQuery);
                    final matchesCategory = _selectedCategory == 'All' || item.category == _selectedCategory;
                    return matchesSearch && matchesCategory;
                  }).toList();

                  if (items.isEmpty) return const Center(child: Text("No items found"));

                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Card(
                        child: ListTile(
                          leading: Image.asset(
                            item.img,
                            width: 60, height: 60, fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, size: 50, color: Colors.grey),
                          ),
                          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('₱${item.price.toStringAsFixed(2)}\n${item.desc}'),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.add_circle, color: Colors.red, size: 30),
                            onPressed: () {
                              _showOrderDialog(item);
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderDialog(FoodItem item) {
    String rice = 'Plain Rice';
    int qty = 1;

    showDialog(
      context: context,
      builder: (alertContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text("Add ${item.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: rice,
                isExpanded: true,
                items: ['Plain Rice', 'Java Rice'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setDialogState(() {
                    rice = newValue!;
                  });
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () {
                      if (qty > 1) setDialogState(() => qty--);
                    },
                  ),
                  Text('$qty', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.red),
                    onPressed: () => setDialogState(() => qty++),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(alertContext),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('users').doc(widget.uid).collection('cart').add({
                  'name': item.name,
                  'price': item.price,
                  'rice': rice,
                  'qty': qty,
                  'img': item.img,
                });
                if (mounted) {
                  Navigator.pop(alertContext);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to Cart')));
                }
              },
              child: const Text("Add to Cart", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}