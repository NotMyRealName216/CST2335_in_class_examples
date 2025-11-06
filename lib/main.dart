import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

import 'db/app_database.dart';
import 'db/shopping_item_dao.dart';
import 'models/shopping_item.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb; // enable web DB shim
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Week9 Master–Detail',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const ShoppingHome(),
    );
  }
}

class ShoppingHome extends StatefulWidget {
  const ShoppingHome({super.key});
  @override
  State<ShoppingHome> createState() => _ShoppingHomeState();
}

class _ShoppingHomeState extends State<ShoppingHome> {
  late AppDatabase _db;
  late ShoppingItemDao _dao;

  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();

  final List<ShoppingItem> _items = [];
  ShoppingItem? _selected; // for DetailsPage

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
      // keep static ID in sync with DB contents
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
    setState(() {
      _items.add(item);
      _nameCtrl.clear();
      _qtyCtrl.clear();
    });
  }

  Future<void> _deleteSelected() async {
    final it = _selected;
    if (it == null) return;
    await _dao.deleteItem(it);
    setState(() {
      _items.removeWhere((e) => e.id == it.id);
      _selected = null; // Details disappears after delete
    });
  }

  void _closeDetails() => setState(() => _selected = null);

  // ---------- UI pieces ----------

  Widget _listPage() {
    return Column(
      children: [
        // Add row (reuses Week8 inputs)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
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
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _items.isEmpty
              ? const Center(child: Text('There are no items in the list'))
              : ListView.builder(
            itemCount: _items.length,
            itemBuilder: (ctx, i) {
              final it = _items[i];
              // TAP opens details (changed from long-press)
              return ListTile(
                title: Text('${i + 1}. ${it.name}'),
                trailing: Text('${it.qty}'),
                onTap: () => setState(() => _selected = it),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _detailsPage() {
    final it = _selected;
    if (it == null) {
      return const Center(
        child: Text('Select an item to see details'),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Item Details',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              _kv('Name', it.name),
              _kv('Quantity', '${it.qty}'),
              _kv('Database ID', '${it.id}'),
              const Spacer(),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: _closeDetails,
                    child: const Text('Close'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonal(
                    onPressed: _deleteSelected,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.withOpacity(0.15),
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text('$k:')),
          Expanded(child: Text(v)),
        ],
      ),
    );
  }

  // Master–Detail: tablet/desktop (landscape & >= 720px wide) vs phone
  Widget _reactiveLayout(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    final bool isWide = (width > height) && (width > 720);

    if (isWide) {
      // Master–Detail side-by-side
      return Row(
        children: [
          Expanded(flex: 2, child: _listPage()),    // left
          const VerticalDivider(width: 1),
          Expanded(flex: 3, child: _detailsPage()), // right
        ],
      );
    } else {
      // Phone/portrait: List OR Details occupying full screen
      if (_selected == null) {
        return _listPage();
      } else {
        return _detailsPage();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping (Week9 Responsive)'),
        actions: [
          if (_selected != null)
            IconButton(
              tooltip: 'Clear selection',
              onPressed: _closeDetails,
              icon: const Icon(Icons.close),
            ),
        ],
      ),
      body: _reactiveLayout(context),
    );
  }
}
