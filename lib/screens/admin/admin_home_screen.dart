import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async'; // Diperlukan untuk fitur Auto-Refresh (Polling)
import '../../providers/auth_provider.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({Key? key}) : super(key: key);

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  // --- PALET WARNA UTAMA BARBERIN ---
  final Color _cardColor = const Color(0xFF14224B);
  final Color _accentColor = const Color(0xFFE5BA42);
  final Color _borderUnselected = const Color(0xFF1F3267);

  // --- STATE VARIABLES ---
  List<dynamic> currentQueue = [];
  bool _isLoading = true;
  Timer? _pollingTimer;

  // ⚠️ PENTING: Ganti dengan IP Address Laptop Kamu (Cek via cmd -> ipconfig)
  final String _baseUrl = "http://localhost/api_barber";

  @override
  void initState() {
    super.initState();
    // Ambil data pertama kali saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchQueueFromDatabase();
    });

    // 🕒 REAL-TIME POLLING: Otomatis cek database tiap 5 detik biar sinkron terus
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      fetchQueueFromDatabase();
    });
  }

  @override
  void dispose() {
    _pollingTimer
        ?.cancel(); // Matikan timer saat pindah halaman/logout demi hemat baterai
    super.dispose();
  }

  // 📥 1. AMBIL DATA DARI MYSQL JALUR PHP (get_barber_queue.php)
  Future<void> fetchQueueFromDatabase() async {
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Konversi username login ke nama asli barber sesuai di database kamu
    String currentBarber = "Alex Rivera";
    if (authProvider.username == 'jordan_smith') {
      currentBarber = "Jordan Smith";
    } else if (authProvider.username == 'alex_rivera') {
      currentBarber = "Alex Rivera";
    } else {
      // Fallback jika authProvider memakai nama asli langsung
      currentBarber = authProvider.username ?? "Alex Rivera";
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/get_barber_queue.php?barber_id=$currentBarber'),
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'success') {
          setState(() {
            currentQueue = result['data'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error fetch data dari database: $e");
    }
  }

  // 📤 2. UPDATE STATUS DI MYSQL SAAT TOMBOL DIKLIK (update_status.php)
  Future<void> updateStatusInDatabase(
    String bookingId,
    String newStatus,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/update_status.php'),
        body: {"id": bookingId, "status": newStatus},
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'success') {
          // Tarik data terbaru setelah status di database sukses diubah
          fetchQueueFromDatabase();
        }
      }
    } catch (e) {
      print("Error update status ke database: $e");
    }
  }

  // 📅 HELPER 1: FORMAT TANGGAL HARI INI (Untuk teks di Header atas)
  String _getFormattedDate() {
    DateTime now = DateTime.now();
    List<String> hari = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
    ];
    String namaHari = hari[now.weekday % 7];

    List<String> bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    String namaBulan = bulan[now.month - 1];

    return "$namaHari, ${now.day} $namaBulan ${now.year}";
  }

  // 📅 🌟 HELPER NEW: MENGUBAH SINGKATAN DARI DB JADI HARI INDONESIA UTUH
  String _getNamaHariDariTanggal(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "Hari -";

    // Ubah ke huruf besar semua biar pencocokan string akurat
    String cleanDate = dateStr.toUpperCase();

    if (cleanDate.contains("SEN")) return "Senin";
    if (cleanDate.contains("SEL")) return "Selasa";
    if (cleanDate.contains("RAB")) return "Rabu";
    if (cleanDate.contains("KAM")) return "Kamis";
    if (cleanDate.contains("JUM")) return "Jumat";
    if (cleanDate.contains("SAB")) return "Sabtu";
    if (cleanDate.contains("MIN")) return "Minggu";

    // Jika tidak ada kecocokan teks singkatan hari, return data asli DB (misal "27")
    return dateStr;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    String barberName = "Alex Rivera";
    if (authProvider.username == 'jordan_smith') {
      barberName = "Jordan Smith";
    } else if (authProvider.username == 'alex_rivera') {
      barberName = "Alex Rivera";
    } else {
      barberName = authProvider.username ?? "Alex Rivera";
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER UTAMA ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HALO, BARBER',
                        style: TextStyle(
                          color: _accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        barberName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Hari ini: ${_getFormattedDate()}',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.greenAccent.withOpacity(0.4),
                      ),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 4,
                          backgroundColor: Colors.greenAccent,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'STATION AKTIF',
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // --- RINGKASAN PANEL ANTREAN ---
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _borderUnselected),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryItem(
                      'Sisa Antrean',
                      '${currentQueue.length} Orang',
                      Icons.people_alt_rounded,
                    ),
                    Container(width: 1, height: 40, color: Colors.white10),
                    _buildSummaryItem(
                      'Antrean Berikutnya',
                      currentQueue.length > 1
                          ? currentQueue[1]['name'] ?? '-'
                          : '-',
                      Icons.skip_next_rounded,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // --- SUB-LABEL ---
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'DAFTAR ANTREAN AKTIF (FIFO)',
                    style: TextStyle(
                      color: Colors.white60,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    'Urutan Waktu',
                    style: TextStyle(color: Colors.white30, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // --- UTAMA: LIST ANTREAN DARI DATABASE ---
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : currentQueue.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada antrean masuk atau semua sudah dicukur! 🎉',
                          style: TextStyle(color: Colors.white38, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: fetchQueueFromDatabase,
                        child: ListView.builder(
                          itemCount: currentQueue.length,
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            final customer = currentQueue[index];
                            bool isServing = customer['status'] == 'Diproses';

                            // 🌟 SINKRONISASI TANGGAL: Membaca kolom `booking_date` dari data PHP kamu
                            String hariBooking = _getNamaHariDariTanggal(
                              customer['booking_date'],
                            );

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isServing
                                    ? _cardColor
                                    : _cardColor.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isServing
                                      ? _accentColor.withOpacity(0.8)
                                      : _borderUnselected,
                                  width: isServing ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: isServing
                                              ? _accentColor
                                              : _borderUnselected,
                                          radius: 18,
                                          child: Text(
                                            "${index + 1}",
                                            style: TextStyle(
                                              color: isServing
                                                  ? Colors.black
                                                  : Colors.white60,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 15),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                customer['name'] ?? 'Pelanggan',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                customer['service'] ??
                                                    'Layanan',
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withOpacity(0.5),
                                                  fontSize: 12,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        // 🌟 TAMPILKAN HARI + JAM HASIL SINKRONISASI DB DI SINI
                                        '$hariBooking, ${customer['time']}',
                                        style: TextStyle(
                                          color: isServing
                                              ? _accentColor
                                              : Colors.white30,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          if (isServing) {
                                            updateStatusInDatabase(
                                              customer['id'].toString(),
                                              'Selesai',
                                            );
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Pelanggan selesai dicukur!',
                                                ),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          } else {
                                            updateStatusInDatabase(
                                              customer['id'].toString(),
                                              'Diproses',
                                            );
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: const Text(
                                                  'Memanggil pelanggan ke kursi cukur!',
                                                ),
                                                backgroundColor: _accentColor,
                                              ),
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isServing
                                              ? Colors.green
                                              : _accentColor,
                                          foregroundColor: isServing
                                              ? Colors.white
                                              : Colors.black,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 6,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: Text(
                                          isServing ? 'Selesai' : 'Panggil',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: _accentColor, size: 24),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
