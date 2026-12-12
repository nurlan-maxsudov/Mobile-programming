import 'package:flutter/material.dart';

/// T14: a shopping list with AnimatedList (or AnimatedGrid in two columns).
class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class ShoppingItem {
  const ShoppingItem(this.name, this.note);
  final String name;
  final String note;
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _duration = Duration(milliseconds: 300);

  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _field = TextEditingController();
  final _items = <ShoppingItem>[
    const ShoppingItem('Milk', '2 litres'),
    const ShoppingItem('Bread', 'whole wheat'),
    const ShoppingItem('Apples', '6 pieces'),
    const ShoppingItem('Rice', '1 kg'),
  ];
  bool _grid = false;
  bool _clearing = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  // AnimatedList and AnimatedGrid have the same insertItem/removeItem API,
  // but no shared public type, so each call picks the one on screen.
  void _insertAt(int index) => _grid
      ? _gridKey.currentState!.insertItem(index, duration: _duration)
      : _listKey.currentState!.insertItem(index, duration: _duration);

  void _removeAt(int index, AnimatedRemovedItemBuilder builder) => _grid
      ? _gridKey.currentState!.removeItem(index, builder, duration: _duration)
      : _listKey.currentState!.removeItem(index, builder, duration: _duration);

  /// "Coffee" or "Coffee, 1 pack": the part after a comma is the note.
  void _add() {
    final text = _field.text.trim();
    if (text.isEmpty) return;
    final comma = text.indexOf(',');
    final item = comma < 0
        ? ShoppingItem(text, 'just added')
        : ShoppingItem(text.substring(0, comma).trim(), text.substring(comma + 1).trim());
    _field.clear();
    setState(() => _items.insert(0, item)); // data first...
    _insertAt(0); // ...then the list, with the same index
  }

  void _remove(int index) {
    final removed = _items[index];
    setState(() => _items.removeAt(index));
    _removeAt(index, (context, animation) => _buildRemoved(removed, animation));
  }

  /// Removes the rows one by one, about 80 ms apart.
  Future<void> _clearAll() async {
    if (_clearing) return;
    setState(() => _clearing = true);
    while (_items.isNotEmpty && mounted) {
      _remove(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    if (mounted) setState(() => _clearing = false);
  }

  Widget _tile(ShoppingItem item, {required bool removing, VoidCallback? onRemove}) {
    return Card(
      child: ListTile(
        leading: Icon(removing ? Icons.radio_button_unchecked : Icons.circle_outlined),
        title: Text(item.name),
        subtitle: Text(removing ? 'removing…' : item.note),
        trailing: removing
            ? null
            : IconButton(tooltip: 'Remove ${item.name}', icon: const Icon(Icons.close), onPressed: onRemove),
      ),
    );
  }

  // A new row slides in from the right.
  Widget _buildInserted(ShoppingItem item, Animation<double> animation) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: _tile(item, removing: false, onRemove: () => _remove(_items.indexOf(item))),
    );
  }

  // A removed row fades and shrinks, still showing its own name.
  Widget _buildRemoved(ShoppingItem item, Animation<double> animation) {
    return FadeTransition(
      opacity: animation,
      child: SizeTransition(sizeFactor: animation, child: _tile(item, removing: true)),
    );
  }

  Widget _buildCollection() {
    if (_grid) {
      return AnimatedGrid(
        key: _gridKey,
        initialItemCount: _items.length,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 2.4,
        ),
        itemBuilder: (context, index, animation) => _buildInserted(_items[index], animation),
      );
    }
    return AnimatedList(
      key: _listKey,
      initialItemCount: _items.length,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemBuilder: (context, index, animation) => _buildInserted(_items[index], animation),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _items.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Show as list' : 'Show as grid',
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: _clearing ? null : () => setState(() => _grid = !_grid),
          ),
          TextButton(onPressed: count == 0 ? null : _clearAll, child: const Text('Clear all')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _field,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                _buildCollection(),
                if (count == 0 && !_clearing)
                  const Center(child: Text('Your list is empty. Add something above.')),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(vertical: 12),
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.primary),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(count == 1 ? '1 item' : '$count items'),
            ),
          ),
        ],
      ),
    );
  }
}
