import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product.dart';
import '../models/user_profile.dart';
import '../utils/app_exception.dart';
import '../utils/date_helper.dart';
import 'seed_data.dart';

class DbService {
  static final _db = FirebaseFirestore.instance;
  static List<Product>? _productCache;

  static String get _uid => FirebaseAuth.instance.currentUser!.uid;
  static DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(_uid);

  static AppException _err(String what, FirebaseException e) =>
      AppException('$what: ${e.message ?? e.code}');

  // ---------- Profil ----------
  static Future<UserProfile> getProfile() async {
    try {
      // Dicoba beberapa kali: tepat setelah daftar, dokumen profil bisa belum sempat tersimpan
      for (var i = 0; i < 6; i++) {
        final doc = await _userDoc.get();
        if (doc.exists) return UserProfile.fromMap(doc.data()!);
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } on FirebaseException catch (e) {
      throw _err('Gagal memuat profil', e);
    }
    throw AppException('Profil tidak ditemukan. Coba keluar lalu masuk lagi.');
  }

  static Future<void> updateProfile(
    String skinGoal,
    int budget,
    int reminderHour,
  ) async {
    try {
      await _userDoc.update({
        'skinGoal': skinGoal,
        'budget': budget,
        'reminderHour': reminderHour,
      });
    } on FirebaseException catch (e) {
      throw _err('Gagal menyimpan', e);
    }
  }

  static Future<void> updateName(String name) async {
    try {
      await _userDoc.update({'name': name});
    } on FirebaseException catch (e) {
      throw _err('Gagal menyimpan nama', e);
    }
  }

  // ---------- Pencatatan rutinitas ----------
  static Future<void> setDone(String date, bool done,
      {bool morning = false}) async {
    try {
      await _userDoc.update({
        morning ? 'morningDates' : 'doneDates': done
            ? FieldValue.arrayUnion([date])
            : FieldValue.arrayRemove([date]),
      });
    } on FirebaseException catch (e) {
      throw _err('Gagal menyimpan catatan', e);
    }
  }

  static Future<void> updatePhoto(String photo) async {
    try {
      await _userDoc.update({'photo': photo});
    } on FirebaseException catch (e) {
      throw _err('Gagal menyimpan foto', e);
    }
  }

  static Future<void> updateSkinType(String type) async {
    try {
      await _userDoc.update({'skinType': type});
    } on FirebaseException catch (e) {
      throw _err('Gagal menyimpan', e);
    }
  }

  static Future<void> updateOwned(List<String> owned) async {
    try {
      await _userDoc.update({'owned': owned});
    } on FirebaseException catch (e) {
      throw _err('Gagal menyimpan', e);
    }
  }

  // ---------- Wishlist ----------
  static CollectionReference<Map<String, dynamic>> get _wishlist =>
      _userDoc.collection('wishlist');

  static Stream<List<Map<String, dynamic>>> watchWishlist() => _wishlist
      .snapshots()
      .map((s) => s.docs.map(_withId).toList()
        ..sort((a, b) => (a['name'] as String).compareTo(b['name'] as String)));

  static Future<List<Map<String, dynamic>>> getWishlist() async =>
      (await _wishlist.get()).docs.map(_withId).toList();

  static Future<void> addWishlist(String name, String note, String photo) async {
    try {
      await _wishlist.add({'name': name, 'note': note, 'photo': photo});
    } on FirebaseException catch (e) {
      throw _err('Gagal menyimpan wishlist', e);
    }
  }

  static Future<void> deleteWishlist(String id) async {
    try {
      await _wishlist.doc(id).delete();
    } on FirebaseException catch (e) {
      throw _err('Gagal menghapus wishlist', e);
    }
  }

  // ---------- Produk milik pengguna ----------
  static CollectionReference<Map<String, dynamic>> get _myProducts =>
      _userDoc.collection('myProducts');

  static Map<String, dynamic> _withId(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
      {...d.data(), 'id': d.id};

  static Stream<List<Map<String, dynamic>>> watchMyProducts() => _myProducts
      .orderBy('expiry')
      .snapshots()
      .map((s) => s.docs.map(_withId).toList());

  static Future<List<Map<String, dynamic>>> getMyProducts() async =>
      (await _myProducts.orderBy('expiry').get()).docs.map(_withId).toList();

  static Future<void> addMyProduct(String name, String type, String expiry,
      [String photo = '']) async {
    try {
      await _myProducts.add({'name': name, 'type': type, 'expiry': expiry, 'photo': photo});
    } on FirebaseException catch (e) {
      throw _err('Gagal menyimpan produk', e);
    }
  }

  static Future<void> deleteMyProduct(String id) async {
    try {
      await _myProducts.doc(id).delete();
    } on FirebaseException catch (e) {
      throw _err('Gagal menghapus produk', e);
    }
  }

  // ---------- Produk ----------
  static Future<List<Product>> getProducts() async {
    if (_productCache != null) return _productCache!;
    try {
      var snap = await _db.collection('products').get();
      final stale =
          snap.docs.isEmpty ||
          snap.docs.any(
            (d) => ((d.data()['v'] ?? 0) as num).toInt() != seedVersion,
          );

      if (stale) {
        try {
          await _reseed(snap.docs);
          snap = await _db.collection('products').get();
        } on FirebaseException {
          // Jika rules melarang menulis, tetap pakai data yang ada
        }
      }

      _productCache = snap.docs
          .map((d) => Product.fromMap(d.id, d.data()))
          .toList();
      return _productCache!;
    } on FirebaseException catch (e) {
      throw _err('Gagal memuat produk', e);
    }
  }

  static Future<void> _reseed(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> oldProducts,
  ) async {
    final oldConflicts = await _db.collection('conflicts').get();
    final batch = _db.batch();

    for (final d in oldProducts) {
      batch.delete(d.reference);
    }
    for (final d in oldConflicts.docs) {
      batch.delete(d.reference);
    }
    for (final p in seedProducts) {
      batch.set(_db.collection('products').doc(), {...p, 'v': seedVersion});
    }
    for (final c in seedConflicts) {
      batch.set(_db.collection('conflicts').doc(), c);
    }
    await batch.commit();
  }

  // ---------- Bentrok bahan aktif ----------
  static Future<List<Map<String, dynamic>>> checkConflicts(
    List<Product> selected,
  ) async {
    try {
      final ingredients = selected
          .map((p) => p.activeIngredient)
          .whereType<String>()
          .toSet()
          .toList();

      final snap = await _db.collection('conflicts').get();
      final found = <Map<String, dynamic>>[];

      for (final doc in snap.docs) {
        final a = doc['a'] as String;
        final b = doc['b'] as String;
        if (ingredients.contains(a) && ingredients.contains(b)) {
          found.add({
            'ingredients': [a, b],
            'reason': doc['reason'],
          });
        }
      }
      // Dua produk dengan bahan aktif keras yang sama
      for (final x in ['aha', 'bha', 'retinol']) {
        if (selected.where((p) => p.activeIngredient == x).length > 1) {
          found.add({
            'ingredients': [x, x],
            'reason': 'Jangan menumpuk dua produk dengan bahan aktif keras yang sama.',
          });
        }
      }
      return found;
    } on FirebaseException catch (e) {
      throw _err('Gagal mengecek bentrok', e);
    }
  }

  // ---------- Cuti darurat ----------
  static Future<Map<String, dynamic>> submitReport({
    required String symptom,
    required int severity,
    String? note,
    String? suspectProduct,
    String photo = '',
  }) async {
    try {
      final profile = await getProfile();
      final pauseDays = {1: 3, 2: 7, 3: 14}[severity]!;

      // Jika sedang cuti, masa cuti diperpanjang dari tanggal berakhirnya
      final today = dateOnly(DateTime.now());
      var base = today;
      var pauseStart = today;
      if (profile.pauseUntil != null) {
        final current = parseYmd(profile.pauseUntil!);
        if (current.isAfter(today)) {
          base = current;
          if (profile.pauseStart != null)
            pauseStart = parseYmd(profile.pauseStart!);
        }
      }
      final pauseUntil = base.add(Duration(days: pauseDays));

      await _userDoc.update({
        'pauseStart': ymd(pauseStart),
        'pauseUntil': ymd(pauseUntil),
        'cycleStart': ymd(pauseUntil), // siklus mulai lagi dari Malam 1
      });

      await _userDoc.collection('reports').add({
        'symptom': symptom,
        'severity': severity,
        'note': note ?? '',
        'photo': photo,
        'suspectProduct': suspectProduct ?? '',
        'pauseDays': pauseDays,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return {
        'pauseUntil': ymd(pauseUntil),
        'pauseDays': pauseDays,
        'extended': base != today,
      };
    } on FirebaseException catch (e) {
      throw _err('Gagal mengirim laporan', e);
    }
  }

  static Future<List<Map<String, dynamic>>> getReports() async {
    try {
      final snap = await _userDoc
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .limit(10)
          .get();
      return snap.docs.map((d) {
        final m = d.data();
        final ts = m['createdAt'];
        return <String, dynamic>{
          ...m,
          'date': ts is Timestamp ? ts.toDate() : null,
        };
      }).toList();
    } on FirebaseException catch (e) {
      throw _err('Gagal memuat riwayat', e);
    }
  }
}
