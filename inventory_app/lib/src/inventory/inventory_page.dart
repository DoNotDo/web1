import 'package:flutter/material.dart';

import 'inventory_repository.dart';
import 'models/inventory_item.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({
    super.key,
    required this.repository,
    required this.usingFirebase,
  });

  final InventoryRepository repository;
  final bool usingFirebase;

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('재고 관리'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                widget.usingFirebase ? 'Firestore' : '로컬',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<InventoryItem>>(
        stream: widget.repository.watchItems(),
        initialData: const [],
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ErrorState(error: snapshot.error);
          }

          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return const _EmptyState();
          }

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return _InventoryTile(
                item: item,
                onMinus: () => _setQty(item, item.quantity - 1),
                onPlus: () => _setQty(item, item.quantity + 1),
                onDelete: () => _delete(item),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _setQty(InventoryItem item, int qty) async {
    if (qty < 0) qty = 0;
    await widget.repository.setQuantity(id: item.id, quantity: qty);
  }

  Future<void> _delete(InventoryItem item) async {
    await widget.repository.deleteItem(item.id);
  }

  Future<void> _showAddDialog() async {
    final result = await showDialog<_AddItemResult>(
      context: context,
      builder: (context) => const _AddItemDialog(),
    );
    if (!mounted || result == null) return;

    await widget.repository.addItem(name: result.name, quantity: result.quantity);
  }
}

class _InventoryTile extends StatelessWidget {
  const _InventoryTile({
    required this.item,
    required this.onMinus,
    required this.onPlus,
    required this.onDelete,
  });

  final InventoryItem item;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(item.name),
      subtitle: Text('수량: ${item.quantity}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onMinus,
            icon: const Icon(Icons.remove),
            tooltip: '감소',
          ),
          IconButton(
            onPressed: onPlus,
            icon: const Icon(Icons.add),
            tooltip: '증가',
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            tooltip: '삭제',
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '재고가 비어있어요.\n오른쪽 아래 + 버튼으로 추가해보세요.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '오류가 발생했어요.\n$error',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
      ),
    );
  }
}

class _AddItemResult {
  _AddItemResult(this.name, this.quantity);

  final String name;
  final int quantity;
}

class _AddItemDialog extends StatefulWidget {
  const _AddItemDialog();

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController(text: '1');

  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('재고 추가'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '품목명',
              hintText: '예: 콜라',
            ),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _qtyController,
            decoration: const InputDecoration(
              labelText: '수량',
              hintText: '예: 10',
            ),
            keyboardType: TextInputType.number,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('추가'),
        ),
      ],
    );
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '품목명을 입력해주세요.');
      return;
    }

    final qty = int.tryParse(_qtyController.text.trim());
    if (qty == null || qty < 0) {
      setState(() => _error = '수량은 0 이상의 숫자여야 해요.');
      return;
    }

    Navigator.of(context).pop(_AddItemResult(name, qty));
  }
}

