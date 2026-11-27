// lib/views/books/book_detail_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/routes/app_router.dart';
import '../../models/book_model.dart';
import '../../models/book_model.dart';
import '../../viewmodels/book_vm.dart';
import '../../views/books/book_form_dialog.dart';

class BookDetailView extends ConsumerWidget {
  final BookModel book;

  const BookDetailView({super.key, required this.book});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(bookProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row('Penulis', book.author),
            if (book.publisher != null) _row('Penerbit', book.publisher!),
            _row('ISBN', book.isbn),
            _row('Tahun Terbit', book.publishedYear.toString()),
            _row('Stok', book.stock.toString()),
            if (book.description != null) ...[
              const SizedBox(height: 8),
              const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(book.description!),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    final saved = await showDialog<bool>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => BookFormDialog(
                        book: book,
                        onSubmit: (payload) => vm.update(book.id, payload),
                      ),
                    );
                    if (saved == true && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Hapus Buku'),
                        content: Text('Hapus "${book.title}"?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                          FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: Colors.red),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Hapus'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await vm.delete(book.id);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('Hapus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
