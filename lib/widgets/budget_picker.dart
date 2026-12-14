import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';
import 'common.dart';

class BudgetPicker extends StatelessWidget {
  final TextEditingController controller;
  const BudgetPicker({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: fieldDecoration('Budget total paket (Rp)', Icons.payments_outlined),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [300000, 500000, 750000, 1000000]
              .map((v) => ActionChip(
                    label: Text(rupiah(v)),
                    onPressed: () => controller.text = '$v',
                  ))
              .toList(),
        ),
      ],
    );
  }
}
