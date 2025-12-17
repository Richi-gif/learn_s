import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:praktikum_1/application/money/money_event.dart';
import 'package:praktikum_1/widget/navigation.dart';

// Import BLoC dan Event
import 'package:praktikum_1/application/money/money_bloc.dart';

// Hapus import:
// import 'package:firebase_auth/firebase_auth.dart'; // DIHAPUS

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  // Fungsi untuk menangani proses logout DIHAPUS dan diganti dengan versi dummy
  void _logout() {
    // Karena Firebase telah dihapus, kita hanya membersihkan transaksi
    // dan menampilkan pesan bahwa logout tidak tersedia tanpa otentikasi.
    context.read<MoneyBloc>().add(ClearAllTransactions());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                "Fungsi Logout tidak tersedia. Mode Firebase telah dinonaktifkan.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil informasi pengguna yang sedang login DIHAPUS dan diganti dengan nilai dummy
    // final user = FirebaseAuth.instance.currentUser; // DIHAPUS
    // final displayName = user?.displayName ?? user?.email ?? "Pengguna"; // DIHAPUS
    // final photoUrl = user?.photoURL; // DIHAPUS

    // Nilai dummy untuk menjaga UI tetap berfungsi
    const displayName = "Pengguna Demo";
    const photoUrl = null; // Tidak ada foto

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          // --- HEADER PROFIL YANG BARU ---
          SliverAppBar(
            pinned: true,
            expandedHeight: 240.0,
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(30),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: const Text(
                'Pengaturan',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white.withOpacity(0.9),
                      // Menampilkan foto profil jika ada, jika tidak, tampilkan inisial
                      backgroundImage:
                          photoUrl != null ? NetworkImage(photoUrl) : null,
                      child: photoUrl == null
                          ? Text(
                              displayName.substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                fontSize: 40,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 40), // Beri jarak dari judul
                  ],
                ),
              ),
            ),
          ),

          // --- DAFTAR MENU PENGATURAN ---
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  _buildSectionTitle('Preferensi'),
                  _buildSettingsItem(
                    icon: Bootstrap.person_fill,
                    title: "Pengaturan Akun",
                    subtitle: "Profil, password, email",
                    onTap: () {
                      // TODO: Tambahkan navigasi ke halaman pengaturan akun
                    },
                  ),
                  _buildSettingsItem(
                    icon: Bootstrap.bell_fill,
                    title: "Notifikasi",
                    subtitle: "Atur pengingat dan pemberitahuan",
                    onTap: () {
                      // TODO: Tambahkan navigasi ke halaman notifikasi
                    },
                  ),
                  _buildSettingsItem(
                    icon: Bootstrap.palette_fill,
                    title: "Tampilan",
                    subtitle: "Ubah tema aplikasi",
                    onTap: () {
                      // TODO: Tambahkan navigasi ke halaman pengaturan tema
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomNavigationBar(selectedIndex: 2),
    );
  }

  // Judul untuk setiap seksi menu
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey[600],
          fontWeight: FontWeight.bold,
          fontSize: 14,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // Widget builder yang diperbarui untuk setiap item menu
  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isLogoutButton = false,
  }) {
    final color = isLogoutButton ? Colors.red.shade700 : Colors.grey.shade800;

    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (isLogoutButton ? Colors.red : Colors.grey).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        trailing: isLogoutButton
            ? null
            : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }
}
