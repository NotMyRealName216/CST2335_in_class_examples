import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping List – Week 6',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class ShoppingItem {
  final String name;
  final int qty;
  ShoppingItem(this.name, this.qty);
}

class _MyHomePageState extends State<MyHomePage> {
  final List<ShoppingItem> _items = [];

  late final TextEditingController _itemController;
  late final TextEditingController _qtyController;

  // Controls whether we force-show the empty message (even if _items had stuff)
  bool _showEmptyMessage = false;

  @override
  void initState() {
    super.initState();
    _itemController = TextEditingController();
    _qtyController = TextEditingController();
  }

  @override
  void dispose() {
    _itemController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  void _addItem() {
    final name = _itemController.text.trim();
    final qtyText = _qtyController.text.trim();

    // If quantity is null/blank or 0 -> clear list and show empty message
    final parsed = int.tryParse(qtyText.isEmpty ? '0' : qtyText) ?? 0;
    if (parsed <= 0) {
      setState(() {
        _items.clear();
        _showEmptyMessage = true;
        _itemController.clear();
        _qtyController.clear();
      });
      return;
    }

    // If quantity is valid but no item name, just nudge the user (don’t change empty state)
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an item name.')),
      );
      return;
    }

    // Valid add: hide empty message and append
    setState(() {
      _showEmptyMessage = false;
      _items.add(ShoppingItem(name, parsed));
      _itemController.clear();
      _qtyController.clear();
    });
  }

  Future<void> _confirmDelete(int index) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this?'),
        content: Text('Remove "${_items[index].name}" from the list?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
        ],
      ),
    );
    if (shouldDelete == true) {
      setState(() {
        _items.removeAt(index);
        // If user deletes the last item, show the empty message naturally
        if (_items.isEmpty) _showEmptyMessage = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final showEmpty = _showEmptyMessage || _items.isEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Input row
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: TextField(
                        controller: _itemController,
                        decoration: const InputDecoration(
                          hintText: 'Type the item here',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Type the quantity here',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    FilledButton.tonal(
                      onPressed: _addItem,
                      child: const Text('Click here'),
                    ),
                  ],
                ),
              ),

              // List or empty message
              Expanded(
                child: showEmpty
                    ? const Center(
                  child: Text(
                    'There are no items in the list',
                    style: TextStyle(fontSize: 16),
                  ),
                )
                    : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return GestureDetector(
                      onLongPress: () => _confirmDelete(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Center(
                          child: Text(
                            '${index + 1}: ${item.name}  quantity: ${item.qty}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
