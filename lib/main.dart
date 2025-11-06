import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

import 'db/app_database.dart';
import 'db/shopping_item_dao.dart';
import 'models/shopping_item.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Use the web database factory when running in a browser
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Week8 Shopping List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const ShoppingPage(),
    );
  }
}

class ShoppingPage extends StatefulWidget {
  const ShoppingPage({super.key});
  @override
  State<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends State<ShoppingPage> {
  late AppDatabase _db;
  late ShoppingItemDao _dao;

  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();

  final List<ShoppingItem> _items = [];

  @override
  void initState() {
    super.initState();
    _openDbAndLoad();
  }

  Future<void> _openDbAndLoad() async {
    _db = await $FloorAppDatabase.databaseBuilder('shopping.db').build();
    _dao = _db.shoppingItemDao;

    final list = await _dao.findAll();
    setState(() {
      _items
        ..clear()
        ..addAll(list);
      // bump ID if db has higher ids
      for (final it in list) {
        if (it.id >= ShoppingItem.ID) ShoppingItem.ID = it.id + 1;
      }
    });
  }

  Future<void> _addItem() async {
    final name = _nameCtrl.text.trim();
    final qty = int.tryParse(_qtyCtrl.text.trim());
    if (name.isEmpty || qty == null || qty <= 0) return;

    final item = ShoppingItem(ShoppingItem.ID++, name, qty);
    await _dao.insertItem(item);
    setState(() => _items.add(item));
    _nameCtrl.clear();
    _qtyCtrl.clear();
  }

  Future<void> _deleteItem(ShoppingItem item) async {
    await _dao.deleteItem(item);
    setState(() => _items.removeWhere((e) => e.id == item.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping List (Week8 + Floor)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Item name'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Qty'),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(onPressed: _addItem, child: const Text('Add')),
            ]),
            const SizedBox(height: 12),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('There are no items in the list'))
                  : ListView.builder(
                itemCount: _items.length,
                itemBuilder: (ctx, i) {
                  final it = _items[i];
                  return ListTile(
                    title: Text('${i + 1}. ${it.name}'),
                    trailing: Text('${it.qty}'),
                    onLongPress: () async {
                      final yes = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Delete item?'),
                          content: Text('Remove "${it.name}"?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(c, false),
                                child: const Text('No')),
                            TextButton(
                                onPressed: () => Navigator.pop(c, true),
                                child: const Text('Yes')),
                          ],
                        ),
                      );
                      if (yes == true) _deleteItem(it);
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
}
