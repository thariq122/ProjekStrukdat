import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // Untuk memformat angka ke Rupiah (Rp)
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({Key? key}) : super(key: key);

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  // --- PALET WARNA BARBERIN ---
  final Color _cardColor = const Color(0xFF14224B);
  final Color _accentColor = const Color(0xFFE5BA42);
  final Color _borderUnselected = const Color(0xFF1F3267);

  // --- STATE LIVE DATA DARI DATABASE ---
  int _liveHeadsCut = 0;
  int _liveEarnings = 0;
  bool _isLoadingStats = true;

  // ⚠️ PENTING: Sesuaikan URL dengan IP Localhost / Laptop kamu
  final String _baseUrl = "http://localhost/api_barber";

  @override
  void initState() {
    super.initState();
    // Ambil data statistik dari database saat halaman dimuat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchBarberStats();
    });
  }

  // 📥 AMBIL DATA STATISTIK REAL-TIME DARI MYSQL
  Future<void> fetchBarberStats() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Konversi username login ke nama asli barber di database
    String currentBarber = "Alex Rivera";
    if (authProvider.username == 'jordan_smith') {
      currentBarber = "Jordan Smith";
    } else if (authProvider.username == 'alex_rivera') {
      currentBarber = "Alex Rivera";
    } else {
      currentBarber = authProvider.username ?? "Alex Rivera";
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/get_barber_stats.php?barber_id=$currentBarber'),
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'success') {
          setState(() {
            _liveHeadsCut = result['total_cut'];
            _liveEarnings = result['total_earnings'];
            _isLoadingStats = false;
          });
        }
      }
    } catch (e) {
      print("Error fetch stats: $e");
      setState(() {
        _isLoadingStats = false; // Matikan loading walau error
      });
    }
  }

  // 💵 HELPER: Mengubah angka int biasa menjadi format Rupiah Rupiah
  String _formatRupiah(int amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    String currentUsername = authProvider.username ?? "alex_rivera";

    // --- INISIALISASI DATA STATIS SINKRON GAMBAR ---
    String barberName = "Alex Rivera";
    String barberRole = "Master Craftsman";
    String barberQuote = "Precision is the only standard.";
    String barberImage = "assets/images/barber1.jpg";
    double barberRating = 4.9;

    if (currentUsername == 'jordan_smith') {
      barberName = "Jordan Smith";
      barberRole = "Executive Barber";
      barberQuote = "Style is a reflection of your attitude.";
      barberImage = "assets/images/barber2.jpg";
      barberRating = 4.8;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh:
              fetchBarberStats, // Tarik ke bawah untuk refresh manual data keuangan
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(
              left: 24,
              right: 24,
              top: 20,
              bottom: 110,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. HEADER HALAMAN ---
                const Text(
                  'PROFIL ADMIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 25),

                // --- 2. KARTU PROFIL UTAMA ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _borderUnselected),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: _accentColor, width: 2),
                              image: DecorationImage(
                                image: NetworkImage(barberImage),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  barberName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  barberRole,
                                  style: TextStyle(
                                    color: _accentColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      const Divider(color: Colors.white10, height: 1),
                      const SizedBox(height: 12),
                      Text(
                        '"$barberQuote"',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // --- 3. SUB-HEADER STATISTIK ---
                const Text(
                  'PERFORMA',
                  style: TextStyle(
                    color: Colors.white60,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),

                // --- 4. GRID STATISTIK KERJA (LIVE DATA) ---
                _isLoadingStats
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : Column(
                        children: [
                          Row(
                            children: [
                              // Box 1: Jumlah Kepala Dicukur (Real-time DB)
                              Expanded(
                                child: _buildStatCard(
                                  Icons.content_cut_rounded,
                                  'Total Dicukur',
                                  '$_liveHeadsCut Orang',
                                  Colors.blueAccent,
                                ),
                              ),
                              const SizedBox(width: 15),
                              // Box 2: Rating Kepuasan
                              Expanded(
                                child: _buildStatCard(
                                  Icons.star_rounded,
                                  'Rating Anda',
                                  '$barberRating / 5.0',
                                  _accentColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),

                          // Box 3: Total Cuan dari DB (Lebar Penuh)
                          _buildStatCard(
                            Icons.monetization_on_rounded,
                            'Total Pendapatan Terakumulasi',
                            _formatRupiah(_liveEarnings),
                            Colors.greenAccent,
                            isFullWidth: true,
                          ),
                        ],
                      ),

                const SizedBox(height: 35),

                // --- 5. TOMBOL LOGOUT ---
                GestureDetector(
                  onTap: () {
                    authProvider.logout();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Berhasil keluar dari mode Barber.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.redAccent.withOpacity(0.3),
                      ),
                    ),
                    child: const Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Log Out dari Akun Barber',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget Builder untuk Kartu Statistik
  Widget _buildStatCard(
    IconData icon,
    String title,
    String value,
    Color iconColor, {
    bool isFullWidth = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderUnselected),
      ),
      child: Row(
        mainAxisAlignment: isFullWidth
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 28),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (isFullWidth)
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white24,
              size: 14,
            ),
        ],
      ),
    );
  }
}
