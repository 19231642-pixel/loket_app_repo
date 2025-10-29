import 'package:flutter/material.dart';

class AppConstants {
  // Daftar jenis tiket dengan harga
  static const Map<String, int> jenisTiketHarga = {
    'Pink Soundcheck': 5000000,
    'Pink': 3500000,
    'Blue': 2500000,
    'Green': 2000000,
    'Purple': 1500000,
    'Orange': 1000000,
    'Yellow': 750000,
    'Gray': 500000,
  };

  // Daftar nama jenis tiket
  static List<String> get jenisTiketList => jenisTiketHarga.keys.toList();

  // Method untuk mendapatkan harga berdasarkan jenis tiket
  static int getHargaTiket(String jenisTiket) {
    return jenisTiketHarga[jenisTiket] ?? 0;
  }

  // Method untuk format currency
  static String formatCurrency(int amount) {
    return 'Rp ${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  // Method untuk menghitung total harga
  static int hitungTotalHarga(int hargaTiket, int jumlahTiket) {
    return hargaTiket * jumlahTiket;
  }
}

class AppColors {
  static const Color primary = Color(0xFFFFC3C3);
  static const Color secondary = Color(0xFF92B4EC);
  static const Color accent = Color(0xFFFF6FB5);
  static const Color dark = Color(0xFF112B3C);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9E9E9E);
}

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.black,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.black,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.black,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    color: AppColors.black,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 14,
    color: AppColors.grey,
  );
}