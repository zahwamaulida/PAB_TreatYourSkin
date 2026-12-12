import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_exception.dart';
import '../widgets/budget_picker.dart';
import '../widgets/common.dart';
import '../widgets/goal_selector.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _budget = TextEditingController(text: '500000');
  String _goal = 'jerawat';
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Nama wajib diisi.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        skinGoal: _goal,
        budget: int.tryParse(_budget.text.trim()) ?? 0,
      );
      // Setelah daftar, Home sudah tampil di bawah halaman ini. Tutup halaman daftar.
      if (mounted) Navigator.pop(context);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat akun', style: AppText.section),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(controller: _name, decoration: fieldDecoration('Nama', Icons.person_outline)),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: fieldDecoration('Email', Icons.mail_outline),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: fieldDecoration('Password (min. 6 karakter)', Icons.lock_outline),
            ),
            const SizedBox(height: 22),
            const Text('Apa target kulitmu?', style: AppText.section),
            const SizedBox(height: 4),
            const Text('Jadwal dan rekomendasi produk akan disesuaikan dengan targetmu.',
                style: AppText.muted),
            const SizedBox(height: 12),
            GoalSelector(value: _goal, onChanged: (v) => setState(() => _goal = v)),
            const SizedBox(height: 14),
            const Text('Berapa budget untuk satu paket produk?', style: AppText.section),
            const SizedBox(height: 4),
            const Text('Satu paket berisi pembersih, eksfoliasi, retinol, serum pagi, pelembap, dan tabir surya.',
                style: AppText.muted),
            const SizedBox(height: 12),
            BudgetPicker(controller: _budget),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.roseDark,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(_loading ? 'Memuat...' : 'Daftar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
