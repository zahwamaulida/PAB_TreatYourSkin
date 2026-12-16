import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';
import '../services/schedule_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_exception.dart';
import '../utils/constants.dart';
import '../widgets/budget_picker.dart';
import '../widgets/common.dart';
import '../widgets/goal_selector.dart';
import '../widgets/logo_mark.dart';
import '../widgets/owned_picker.dart';
import '../widgets/skin_type_picker.dart';
import '../widgets/photo.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _load() async {
    try {
      final p = await DbService.getProfile();
      if (mounted) setState(() => _profile = p);
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  // Simpan perubahan pengaturan lalu perbarui pengingat
  Future<void> _apply({String? goal, int? budget, int? hour}) async {
    final p = _profile!;
    try {
      await DbService.updateProfile(
          goal ?? p.skinGoal, budget ?? p.budget, hour ?? p.reminderHour);
      final np = await DbService.getProfile();
      await NotificationService.rescheduleAll(np);
      if (!mounted) return;
      setState(() => _profile = np);
      _toast('Perubahan disimpan.');
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  // ---------- Lembar edit ----------
  Future<void> _sheet(String title, Widget Function(StateSetter setSheet) body) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.section),
              const SizedBox(height: 14),
              body(setSheet),
            ],
          ),
        ),
      ),
    );
  }

  Widget _saveButton(BuildContext ctx, VoidCallback onSave) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () {
          Navigator.pop(ctx);
          onSave();
        },
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.roseDark,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Text('Simpan'),
      ),
    );
  }

  void _editGoal() {
    var sel = _profile!.skinGoal;
    _sheet('Target kulit', (setSheet) {
      return Column(
        children: [
          GoalSelector(value: sel, onChanged: (v) => setSheet(() => sel = v)),
          _saveButton(context, () => _apply(goal: sel)),
        ],
      );
    });
  }

  void _editBudget() {
    final c = TextEditingController(text: '${_profile!.budget}');
    _sheet('Budget paket produk', (setSheet) {
      return Column(
        children: [
          BudgetPicker(controller: c),
          const SizedBox(height: 14),
          _saveButton(context, () => _apply(budget: int.tryParse(c.text.trim()) ?? 0)),
        ],
      );
    });
  }

  void _editHour() {
    var sel = _profile!.reminderHour;
    _sheet('Jam pengingat malam', (setSheet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [18, 19, 20, 21, 22]
                .map((h) => ChoiceChip(
                      label: Text('$h.00 WIB'),
                      selected: sel == h,
                      selectedColor: AppColors.blush,
                      onSelected: (_) => setSheet(() => sel = h),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          _saveButton(context, () => _apply(hour: sel)),
        ],
      );
    });
  }

  Future<void> _editSkinType() async {
    final t = await showSkinTypeFlow(context, current: _profile!.skinType);
    if (t == null) return;
    try {
      await DbService.updateSkinType(t);
      await _load();
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _editOwned() async {
    final r = await showOwnedDialog(context, _profile!.owned ?? const []);
    if (r == null) return;
    try {
      await DbService.updateOwned(r);
      await _load();
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _editPhoto() async {
    final x = await pickPhoto(context);
    if (x == null) return;
    try {
      await DbService.updatePhoto(x);
      await _load();
      _toast('Foto profil diperbarui.');
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _editName() async {
    final c = TextEditingController(text: _profile!.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah nama'),
        content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Nama')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true || c.text.trim().isEmpty) return;
    try {
      await DbService.updateName(c.text.trim());
      await _load();
      _toast('Nama diperbarui.');
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu perlu masuk lagi untuk memakai aplikasi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar', style: TextStyle(color: AppColors.roseDark)),
          ),
        ],
      ),
    );
    // Setelah keluar, main.dart otomatis menampilkan layar login
    if (ok == true) await AuthService.logout();
  }

  void _about() {
    showAboutDialog(
      context: context,
      applicationName: 'TreatYourSkin',
      applicationVersion: '1.0.0',
      applicationIcon: const LogoMark(size: 48),
      children: const [
        SizedBox(height: 12),
        Text('Pelacak perawatan wajah dengan skin cycling 4 malam yang menyesuaikan target kulitmu.'),
      ],
    );
  }

  void _notes() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Catatan penting'),
        content: const Text(
          'Panduan di aplikasi ini bersifat umum dan bukan pengganti saran dokter kulit.\n\n'
          'Retinol tidak dianjurkan untuk ibu hamil atau menyusui.\n\n'
          'Hentikan pemakaian dan konsultasikan ke dokter kulit jika wajah terasa sangat perih, bengkak, atau muncul ruam yang menyebar.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Mengerti')),
        ],
      ),
    );
  }

  // ---------- Komponen tampilan ----------
  Widget _group(List<Widget> tiles) {
    final children = <Widget>[];
    for (var i = 0; i < tiles.length; i++) {
      if (i > 0) {
        children.add(const Divider(height: 1, thickness: 1, indent: 64, color: AppColors.line));
      }
      children.add(tiles[i]);
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x14B65A6B), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    String? value,
    VoidCallback? onTap,
    Color color = AppColors.roseDark,
    bool chevron = true,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withAlpha(30),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: AppText.title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Text(value, overflow: TextOverflow.ellipsis, style: AppText.muted),
            ),
          if (chevron) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
                fontSize: 11,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
                color: AppColors.muted)),
      );

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppText.heading),
          const SizedBox(height: 2),
          Text(label, style: AppText.muted),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    final top = MediaQuery.of(context).padding.top;

    if (p == null) {
      // Tombol keluar tetap tersedia walau profil gagal dimuat
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.rose),
            const SizedBox(height: 20),
            TextButton(onPressed: AuthService.logout, child: const Text('Keluar')),
          ],
        ),
      );
    }

    final initial = p.name.trim().isEmpty ? '?' : p.name.trim()[0].toUpperCase();

    return ListView(
      padding: EdgeInsets.fromLTRB(16, top + 16, 16, 24),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text('Profil', style: AppText.heading),
        ),
        const SizedBox(height: 20),

        // ---------- Avatar dan identitas ----------
        Center(
          child: Column(
            children: [
              GestureDetector(
                onTap: _editPhoto,
                child: Stack(
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFF6C1B8), Color(0xFFD9808E)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: p.photo.isNotEmpty
                          ? ClipOval(child: photoImage(p.photo, 92))
                          : Text(initial,
                          style: const TextStyle(
                              fontFamily: 'serif',
                              color: Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.w700)),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.line),
                        ),
                        child: const Icon(Icons.photo_camera, size: 14, color: AppColors.roseDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _editName,
                icon: const Icon(Icons.edit, size: 14, color: AppColors.roseDark),
                label: Text(p.name, style: AppText.section),
              ),
              const SizedBox(height: 2),
              Text(p.email, style: AppText.muted),
              const SizedBox(height: 10),
              Pill(skinGoals[p.skinGoal] ?? p.skinGoal, icon: Icons.flag_outlined),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ---------- Statistik ----------
        SoftCard(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              _stat('${ScheduleService.streak(p)}', 'hari beruntun'),
              Container(width: 1, height: 36, color: AppColors.line),
              _stat('${p.doneDates.length}', 'rutinitas tercatat'),
            ],
          ),
        ),

        // ---------- Akun ----------
        _label('Akun'),
        _group([
          _tile(icon: Icons.person_outline, title: 'Nama', value: p.name, onTap: _editName),
          _tile(icon: Icons.mail_outline, title: 'Email', value: p.email, chevron: false),
        ]),

        // ---------- Preferensi ----------
        _label('Preferensi'),
        _group([
          _tile(
              icon: Icons.flag_outlined,
              title: 'Target kulit',
              value: skinGoals[p.skinGoal],
              onTap: _editGoal),
          _tile(
              icon: Icons.payments_outlined,
              title: 'Budget paket produk',
              value: rupiah(p.budget),
              onTap: _editBudget),
          _tile(
              icon: Icons.notifications_none,
              title: 'Jam pengingat malam',
              value: '${p.reminderHour}.00 WIB',
              onTap: _editHour),
          _tile(
              icon: Icons.face_retouching_natural,
              title: 'Tipe kulit',
              value: skinTypeLabels[p.skinType] ?? 'Belum diisi',
              onTap: _editSkinType),
          _tile(
              icon: Icons.checklist,
              title: 'Produk yang kupunya',
              value: '${(p.owned ?? const []).length} dari ${Product.typeLabels.length} jenis',
              onTap: _editOwned),
        ]),

        // ---------- Lainnya ----------
        _label('Lainnya'),
        _group([
          _tile(
              icon: Icons.info_outline,
              title: 'Catatan penting',
              color: AppColors.sageDark,
              onTap: _notes),
          _tile(
              icon: Icons.spa_outlined,
              title: 'Tentang aplikasi',
              color: AppColors.sageDark,
              onTap: _about),
        ]),

        _group([
          _tile(
              icon: Icons.logout,
              title: 'Keluar',
              color: const Color(0xFFD64545),
              chevron: false,
              onTap: _confirmLogout),
        ]),

        const Center(
          child: Text('TreatYourSkin v1.0.0', style: AppText.muted),
        ),
      ],
    );
  }
}
