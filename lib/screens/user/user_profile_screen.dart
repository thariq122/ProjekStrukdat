import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart'; // Pastikan path import halaman edit profile ini sudah benar

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({Key? super.key});

  @override
  Widget build(BuildContext context) {
    // Mengambil data sesi user dari AuthProvider secara dinamis
    final authProvider = Provider.of<AuthProvider>(context);
    String username = authProvider.username ?? 'Pelanggan';
    String email = authProvider.email ?? 'Tidak ada email';
    String phone = authProvider.phone ?? 'Tidak ada nomor telepon';
    final String? profileImagePath =
        authProvider.profileImagePath; // Ambil data path foto terkini

    return Scaffold(
      backgroundColor: Colors
          .transparent, // Transparan agar menyatu dengan gradasi dasar dari MainNav
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: 30.0,
            right: 30.0,
            top: 40.0,
            bottom: 120.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // JUDUL HALAMAN STYLE FIGMA
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Profil Saya',
                  style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // AVATAR BINGKAI EMAS BERSIH (TERINTEGRASI LOGIC DYNAMIC IMAGE)
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFE5BA42),
                    width: 2.5,
                  ), // Ring Emas Mewah
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE5BA42).withOpacity(0.2),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: const Color(0xFF0D1B3E),
                  // Menggunakan NetworkImage agar kompatibel dengan Blob URL dari Chrome
                  backgroundImage: authProvider.profileImagePath != null
                      ? NetworkImage(authProvider.profileImagePath!)
                      : null,
                  child: authProvider.profileImagePath == null
                      ? const Icon(
                          Icons.person,
                          size: 60,
                          color: Colors.white70,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              // NAMA UTAMA USER
              Text(
                username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 20),

              // KARTU LOYALTY GOLD MEMBER MEWAH STYLE FIGMA ✨
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFE5BA42).withOpacity(0.15),
                      const Color(0xFF9A7A1C).withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: const Color(0xFFE5BA42).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.workspace_premium,
                              color: Color(0xFFE5BA42),
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'GOLD MEMBER',
                              style: TextStyle(
                                color: Color(0xFFE5BA42),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5BA42).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '2,450 PT',
                            style: TextStyle(
                              color: Color(0xFFE5BA42),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Progress Bar Indikator Menuju Platinum
                    Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            return Container(
                              width: constraints.maxWidth * 0.75,
                              height: 5,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5BA42),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '550 points until Platinum tier',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // BLOK INFORMASI DETAIL DATA AKUN (GLASSMORPHISM STYLE)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(
                    0.03,
                  ), // Efek transparan tipis senada Beranda
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  children: [
                    // OPSI EDIT PROFILE (UNTUK GANTI NAMA & FOTO)
                    InkWell(
                      onTap: () {
                        // Navigasi masuk ke halaman EditProfileScreen secara fungsional
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit_note,
                              color: Color(0xFFE5BA42),
                              size: 24,
                            ),
                            const SizedBox(width: 15),
                            const Expanded(
                              child: Text(
                                'Edit Profil',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.white.withOpacity(0.3),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Divider(color: Colors.white10, height: 1),
                    ),
                    _buildProfileItem(Icons.mail_outline, 'Email', email),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Divider(color: Colors.white10, height: 1),
                    ),
                    _buildProfileItem(
                      Icons.phone_android,
                      'No. Telepon',
                      phone,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Divider(color: Colors.white10, height: 1),
                    ),
                    _buildProfileItem(
                      Icons.verified_user_outlined,
                      'Status Akun',
                      'Aktif / Terverifikasi',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // TOMBOL LOGOUT UTK KEMBALI KE LOGIN SCREEN
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  onPressed: () {
                    authProvider.logout();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Berhasil keluar dari akun.'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, color: Colors.redAccent, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Log Out',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Fungsi pembantu baris baris info data item profil
  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFE5BA42), size: 22), // Icon emas
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
