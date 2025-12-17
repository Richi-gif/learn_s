import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:icons_plus/icons_plus.dart';

// Import BLoC, Event, State, dan Model Anda
import 'package:praktikum_1/application/money/money_bloc.dart';
import 'package:praktikum_1/application/money/money_event.dart';
import 'package:praktikum_1/application/money/money_state.dart';
import 'package:praktikum_1/service/money/money_model.dart';

// Import halaman CRUD dan Navigasi
import 'package:praktikum_1/widget/moneycrud.dart';
import 'package:praktikum_1/widget/navigation.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      // Menggunakan BlocBuilder untuk mendapatkan data transaksi
      body: BlocBuilder<MoneyBloc, MoneyState>(
        builder: (context, state) {
          // Menampilkan loading indicator saat data dimuat
          if (state is MoneyLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          // Jika data berhasil dimuat
          if (state is MoneyLoaded) {
            final transactions = state.transactions;
            // Hitung total pemasukan, pengeluaran, dan saldo
            final totalIncome = transactions
                .where((t) => t.type == 'in')
                .fold(0, (sum, item) => sum + item.amount);
            final totalOutcome = transactions
                .where((t) => t.type == 'out')
                .fold(0, (sum, item) => sum + item.amount);
            final balance = totalIncome - totalOutcome;

            // Tampilan utama menggunakan CustomScrollView untuk efek header
            return CustomScrollView(
              slivers: [
                _buildHeader(context, totalIncome, totalOutcome, balance),
                _buildTransactionTitle(context, transactions.isNotEmpty),
                if (transactions.isNotEmpty)
                  _buildTransactionList(context, transactions)
                else
                  _buildEmptyState(),
              ],
            );
          }
          // Jika terjadi error
          if (state is MoneyError) {
            return Center(child: Text('Terjadi error: ${state.message}'));
          }
          // Tampilan default jika belum ada data (atau state lainnya)
          return CustomScrollView(
            slivers: [
              _buildHeader(context, 0, 0, 0),
              _buildTransactionTitle(context, false),
              _buildEmptyState(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MoneyCrudPage()),
          );
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: const CustomNavigationBar(selectedIndex: 0),
    );
  }

  // --- WIDGET HEADER (BAGIAN YANG DIPERBAIKI) ---
  Widget _buildHeader(
      BuildContext context, int income, int outcome, int balance) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return SliverAppBar(
      automaticallyImplyLeading: false,
      pinned: true,
      expandedHeight: 240.0, // Sedikit menambah tinggi untuk ruang
      backgroundColor: Theme.of(context).colorScheme.primary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      // Judul ini hanya akan muncul saat AppBar dalam keadaan collapsed
      title: const Text('Money Tracker'),
      flexibleSpace: FlexibleSpaceBar(
        // Kita tidak lagi menggunakan properti 'title' di sini untuk menghindari tumpang tindih
        background: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment:
                  MainAxisAlignment.end, // Konten diratakan ke bawah
              children: [
                // Bagian saldo utama
                const Text(
                  'Total Saldo',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  currencyFormatter.format(balance),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24), // Memberi jarak

                // Bagian ringkasan pemasukan dan pengeluaran
                Row(
                  children: [
                    _buildIncomeOutcomeCard('Pemasukan', income, Colors.green),
                    const SizedBox(width: 10),
                    _buildIncomeOutcomeCard('Pengeluaran', outcome, Colors.red),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Kartu kecil untuk Pemasukan/Pengeluaran di dalam header
  Widget _buildIncomeOutcomeCard(String title, int amount, Color color) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Expanded(
      child: Row(
        children: [
          Icon(title == 'Pemasukan' ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white70)),
              Text(
                currencyFormatter.format(amount),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Judul untuk bagian daftar transaksi
  Widget _buildTransactionTitle(BuildContext context, bool hasTransactions) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        child: Text(
          'Riwayat Transaksi',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }

  // Daftar transaksi
  Widget _buildTransactionList(
      BuildContext context, List<MoneyTransaction> transactions) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final transaction = transactions[index];
            return TransactionCard(transaction: transaction);
          },
          childCount: transactions.length,
        ),
      ),
    );
  }

  // Tampilan saat tidak ada transaksi
  Widget _buildEmptyState() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Bootstrap.inbox, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'Belum ada transaksi',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 80), // Beri jarak dari bottom nav bar
        ],
      ),
    );
  }
}

// Widget terpisah untuk setiap item kartu transaksi
class TransactionCard extends StatelessWidget {
  final MoneyTransaction transaction;

  const TransactionCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final isIncome = transaction.type == 'in';
    final color = isIncome ? Colors.green : Colors.red;
    final icon = isIncome
        ? Bootstrap.box_arrow_in_down_right
        : Bootstrap.box_arrow_up_right;

    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      transaction.description,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormatter.format(transaction.amount),
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            // Tombol Edit & Delete
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_note,
                      color: Colors.blueAccent, size: 24),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MoneyCrudPage(transaction: transaction),
                      ),
                    );
                  },
                  tooltip: 'Edit',
                  splashRadius: 20,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent, size: 24),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Konfirmasi Hapus'),
                        content: const Text(
                            'Anda yakin ingin menghapus transaksi ini?'),
                        actions: [
                          TextButton(
                            child: const Text('Batal'),
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                          TextButton(
                            child: const Text('Hapus',
                                style: TextStyle(color: Colors.red)),
                            onPressed: () {
                              context
                                  .read<MoneyBloc>()
                                  .add(DeleteTransaction(transaction.id));
                              Navigator.pop(dialogContext);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  tooltip: 'Delete',
                  splashRadius: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
