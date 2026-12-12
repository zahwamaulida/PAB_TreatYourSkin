// DATA CONTOH tanpa merek. Ganti dengan produk dan harga asli sesuai kebutuhanmu.
// Naikkan seedVersion setiap kali kamu mengubah isi daftar ini, supaya Firestore
// otomatis diperbarui saat aplikasi dibuka.

const int seedVersion = 2;

const List<Map<String, dynamic>> seedProducts = [
  // ---------- Pembersih ----------
  {
    'name': 'Gentle Gel Cleanser', 'type': 'cleanser', 'activeIngredient': null,
    'price': 45000, 'goal': 'semua',
    'desc': 'Pembersih berbusa tipis yang tidak membuat kulit terasa kesat.',
  },
  {
    'name': 'Hydrating Cream Cleanser', 'type': 'cleanser', 'activeIngredient': null,
    'price': 85000, 'goal': 'semua',
    'desc': 'Pembersih krim untuk kulit kering atau sensitif, membantu menjaga pelindung kulit.',
  },

  // ---------- Eksfoliasi (Malam 1) ----------
  {
    'name': 'BHA 1% Gentle Toner', 'type': 'exfoliant', 'activeIngredient': 'bha',
    'price': 65000, 'goal': 'jerawat',
    'desc': 'BHA kadar rendah untuk pemula. Larut dalam minyak sehingga membersihkan pori.',
  },
  {
    'name': 'Salicylic Acid 2% (BHA) Toner', 'type': 'exfoliant', 'activeIngredient': 'bha',
    'price': 90000, 'goal': 'jerawat',
    'desc': 'BHA 2% membantu mengurai sumbatan pori penyebab komedo dan jerawat.',
  },
  {
    'name': 'Lactic Acid 5% (AHA) Serum', 'type': 'exfoliant', 'activeIngredient': 'aha',
    'price': 75000, 'goal': 'kusam,flek',
    'desc': 'AHA lembut yang juga melembapkan. Cocok untuk memulai eksfoliasi.',
  },
  {
    'name': 'Glycolic Acid 7% (AHA) Toner', 'type': 'exfoliant', 'activeIngredient': 'aha',
    'price': 110000, 'goal': 'kusam',
    'desc': 'AHA yang mengangkat sel kulit mati agar wajah tampak lebih cerah.',
  },
  {
    'name': 'Mandelic Acid 8% Serum', 'type': 'exfoliant', 'activeIngredient': 'aha',
    'price': 130000, 'goal': 'flek',
    'desc': 'Molekulnya besar sehingga lebih lembut; cocok untuk flek dan kulit mudah iritasi.',
  },

  // ---------- Retinol (Malam 2) ----------
  {
    'name': 'Retinol 0.2% Serum', 'type': 'retinoid', 'activeIngredient': 'retinol',
    'price': 95000, 'goal': 'semua',
    'desc': 'Dosis rendah untuk pemula. Membantu pembaruan sel kulit secara bertahap.',
  },
  {
    'name': 'Retinol 0.3% + Peptide Serum', 'type': 'retinoid', 'activeIngredient': 'retinol',
    'price': 135000, 'goal': 'jerawat,kusam',
    'desc': 'Retinol dengan peptida untuk membantu meratakan tekstur dan mengurangi jerawat.',
  },
  {
    'name': 'Retinol 0.5% Serum', 'type': 'retinoid', 'activeIngredient': 'retinol',
    'price': 150000, 'goal': 'flek,kusam',
    'desc': 'Dosis lebih tinggi untuk kulit yang sudah terbiasa dengan retinol.',
  },

  // ---------- Serum pagi ----------
  {
    'name': 'Niacinamide 5% Serum', 'type': 'serum', 'activeIngredient': 'niacinamide',
    'price': 70000, 'goal': 'jerawat',
    'desc': 'Membantu mengontrol minyak dan menenangkan kulit berjerawat.',
  },
  {
    'name': 'Vitamin C 10% Serum', 'type': 'serum', 'activeIngredient': 'vitamin_c',
    'price': 85000, 'goal': 'kusam,flek',
    'desc': 'Antioksidan untuk pagi hari yang membantu mencerahkan dan memudarkan noda.',
  },
  {
    'name': 'Vitamin C 15% + Ferulic Serum', 'type': 'serum', 'activeIngredient': 'vitamin_c',
    'price': 180000, 'goal': 'kusam,flek',
    'desc': 'Formula vitamin C yang lebih kuat dan stabil untuk kulit yang sudah terbiasa.',
  },

  // ---------- Pelembap ----------
  {
    'name': 'Light Gel Moisturizer', 'type': 'moisturizer', 'activeIngredient': 'niacinamide',
    'price': 60000, 'goal': 'semua',
    'desc': 'Gel ringan yang tidak lengket, cocok untuk kulit berminyak.',
  },
  {
    'name': 'Soothing Gel Cream', 'type': 'moisturizer', 'activeIngredient': 'centella',
    'price': 85000, 'goal': 'semua',
    'desc': 'Krim gel penenang untuk kulit yang baru terkena eksfoliasi atau retinol.',
  },
  {
    'name': 'Ceramide Barrier Cream', 'type': 'moisturizer', 'activeIngredient': 'ceramide',
    'price': 130000, 'goal': 'semua',
    'desc': 'Ceramide membantu memperkuat pelindung kulit, terutama di malam pemulihan.',
  },

  // ---------- Tabir surya ----------
  {
    'name': 'Sunscreen Gel SPF 30', 'type': 'sunscreen', 'activeIngredient': null,
    'price': 55000, 'goal': 'semua',
    'desc': 'Tabir surya ringan untuk pemakaian harian.',
  },
  {
    'name': 'Sunscreen Serum SPF 50 PA++++', 'type': 'sunscreen', 'activeIngredient': null,
    'price': 95000, 'goal': 'semua',
    'desc': 'Perlindungan tinggi, wajib saat memakai retinol dan eksfoliasi.',
  },
];

const List<Map<String, dynamic>> seedConflicts = [
  {'a': 'retinol', 'b': 'aha', 'reason': 'Retinol + AHA di waktu yang sama berisiko membuat kulit iritasi dan pelindung kulit rusak.'},
  {'a': 'retinol', 'b': 'bha', 'reason': 'Retinol + BHA di waktu yang sama berisiko membuat kulit iritasi dan kering berlebih.'},
  {'a': 'retinol', 'b': 'benzoyl_peroxide', 'reason': 'Benzoyl peroxide dapat menurunkan efektivitas retinol dan menambah iritasi.'},
  {'a': 'aha', 'b': 'bha', 'reason': 'Dua eksfoliasi sekaligus terlalu keras untuk kulit. Pakai di malam berbeda.'},
  {'a': 'retinol', 'b': 'vitamin_c', 'reason': 'Sebaiknya dipisah: vitamin C pagi hari, retinol malam hari.'},
  {'a': 'aha', 'b': 'vitamin_c', 'reason': 'Kombinasi asam kuat dapat memicu iritasi. Pisahkan waktu pemakaiannya.'},
];
