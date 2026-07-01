import 'package:flutter/material.dart';

class TrashItem {
  final String name;
  final String binType;
  final Color color;

  TrashItem(this.name, this.binType, this.color);
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final List<TrashItem> _allItems = [
    TrashItem("Pizza Box", "Paper", Colors.blue),
    TrashItem("Old Charger", "E-Waste", Colors.red),
    TrashItem("Glass Bottle", "Glass", Colors.green),
    TrashItem("Plastic Bag", "Plastic", Colors.yellow.shade700),
    TrashItem("Banana Peel", "Organic", Colors.orange),
    TrashItem("Newspaper", "Paper", Colors.blue),
    TrashItem("Broken Phone", "E-Waste", Colors.red),
    TrashItem("Wine Glass", "Glass", Colors.green),
    TrashItem("Yogurt Pot", "Plastic", Colors.yellow.shade700),
    TrashItem("Egg Shells", "Organic", Colors.orange),
  ];

  List<TrashItem> _filteredItems = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredItems = _allItems;
  }

  void _filter(String query) {
    setState(() {
      _filteredItems = _allItems
          .where((item) => item.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Waste Search"),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: "Search waste item...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _filter,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                return ListTile(
                  title: Text(item.name),
                  subtitle: Text("Bin: ${item.binType}"),
                  trailing: Container(
                    width: 20,
                    height: 20,
                    color: item.color,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
