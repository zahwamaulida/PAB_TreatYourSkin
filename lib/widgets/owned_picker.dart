import 'package:flutter/material.dart';
import '../models/product.dart';

/// Dialog centang produk skincare yang sudah dimiliki pengguna.
/// Mengembalikan daftar jenis produk (mis. 'cleanser'), atau null jika dibatalkan.
Future<List<String>?> showOwnedDialog(
  BuildContext context,
  List<String> initial, {
  bool dismissible = true,
}) {
  final sel = {...initial};
  return showDialog<List<String>>(
    context: context,
    barrierDismissible: dismissible,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialog) => AlertDialog(
        title: const Text('Produk yang kamu punya'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Centang yang sudah kamu miliki. Yang tidak dicentang akan '
                  'ditandai "belum punya" di rutinitasmu.'),
              ...Product.typeLabels.entries.map((e) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(e.value),
                    value: sel.contains(e.key),
                    onChanged: (v) => setDialog(() {
                      v == true ? sel.add(e.key) : sel.remove(e.key);
                    }),
                  )),
            ],
          ),
        ),
        actions: [
          if (dismissible)
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, sel.toList()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}
