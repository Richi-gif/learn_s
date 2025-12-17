import 'dart:convert';
import 'dart:html' as web; // Menggunakan dart:html untuk akses localStorage
import 'package:praktikum_1/service/money/money_model.dart'; // Pastikan path ini benar

class DBHelper {
  // Kunci unik untuk menyimpan data di localStorage
  static const _storageKey = 'transactions';

  // Fungsi internal untuk mengambil daftar transaksi dari localStorage
  static List<MoneyTransaction> _getTransactions() {
    final data = web.window.localStorage[_storageKey];
    if (data != null) {
      // Decode string JSON menjadi List
      final list = jsonDecode(data) as List;
      // Ubah setiap item di list menjadi objek MoneyTransaction
      return list.map((e) => MoneyTransaction.fromJson(e)).toList();
    }
    // Kembalikan list kosong jika tidak ada data
    return [];
  }

  // Fungsi internal untuk menyimpan daftar transaksi ke localStorage
  static void _saveTransactions(List<MoneyTransaction> list) {
    // Ubah list objek menjadi string JSON dan simpan
    web.window.localStorage[_storageKey] =
        jsonEncode(list.map((e) => e.toJson()).toList());
  }

  /// Mengambil semua transaksi.
  static List<MoneyTransaction> getAll() => _getTransactions();

  /// Menambahkan satu transaksi baru.
  static void insert(MoneyTransaction transaction) {
    final list = _getTransactions();
    list.add(transaction);
    _saveTransactions(list);
  }

  /// Memperbarui transaksi yang sudah ada berdasarkan ID.
  static void update(MoneyTransaction transaction) {
    final list = _getTransactions();
    final index = list.indexWhere((e) => e.id == transaction.id);
    if (index != -1) {
      list[index] = transaction;
    }
    _saveTransactions(list);
  }

  /// Menghapus transaksi berdasarkan ID.
  static void delete(String id) {
    final list = _getTransactions();
    list.removeWhere((e) => e.id == id);
    _saveTransactions(list);
  }

  // --- BARU: Fungsi untuk membersihkan semua data transaksi ---
  /// Menghapus semua transaksi dari localStorage.
  static void clearAll() {
    web.window.localStorage.remove(_storageKey);
  }
}
