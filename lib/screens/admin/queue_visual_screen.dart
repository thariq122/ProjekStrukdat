import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async'; // Diperlukan untuk fitur Auto-Refresh (Polling)
import '../../providers/auth_provider.dart';

class QueueVisualScreen extends StatefulWidget {
  const QueueVisualScreen({Key? key}) : super(key: key);

  @override
  State<QueueVisualScreen> createState() => _QueueVisualScreenState();
}

class _QueueVisualScreenState extends State<QueueVisualScreen> {
  // --- PALET WARNA UTAMA BARBERIN ---
  final Color _cardColor = const Color(0xFF14224B);
  final Color _accentColor = const Color(0xFFE5BA42);
  final Color _borderUnselected = const Color(0xFF1F3267);

  // --- STATE LIVE DATA ---
  List<dynamic> _fullQueue = [];
  dynamic
  _activeCustomer; // 🌟 Diubah ke dynamic agar fleksibel menerima tipe LinkedMap
  List<dynamic> _waitingCustomers = [];
  bool _isLoading = true;
  Timer? _pollingTimer;

  // ⚠️ PENTING: Ganti dengan IP Address Laptop Kamu (Cek via cmd -> ipconfig)
  final String _baseUrl = "http://localhost/api_barber";

  @override
  void initState() {
    super.initState();
    // Ambil data pertama kali saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchVisualQueue();
    });

    // 🕒 REAL-TIME POLLING: Sinkronisasi visual otomatis tiap 5 detik
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      fetchVisualQueue();
    });
  }

  @override
  void dispose() {
    _pollingTimer
        ?.cancel(); // Matikan timer saat berpindah halaman demi hemat resource
    super.dispose();
  }

  // 📥 AMBIL DATA ANTRIAN AKTIF DARI DATABASE JALUR PHP
  Future<void> fetchVisualQueue() async {
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Konversi username login ke nama asli barber sesuai database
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
        Uri.parse('$_baseUrl/get_barber_queue.php?barber_id=$currentBarber'),
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'success') {
          List<dynamic> data = result['data'];

          setState(() {
            _fullQueue = data;

            // 🪑 1. Cari pelanggan yang berstatus 'Diproses' untuk ditaruh di Kursi Potong
            // Menggunakan cast .cast<Map<dynamic, dynamic>?>() atau di-filter manual agar aman
            final found = data
                .where((element) => element['status'] == 'Diproses')
                .toList();
            if (found.isNotEmpty) {
              _activeCustomer = found.first;
            } else {
              _activeCustomer =
                  null; // Set null jika tidak ada yang sedang dipotong
            }

            // 🛋️ 2. Cari semua pelanggan berstatus 'Pending' untuk ditaruh di Sofa Tunggu
            _waitingCustomers = data
                .where((element) => element['status'] == 'Pending')
                .toList();

            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error fetch visual queue: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    String currentUsername = authProvider.username ?? "barber_admin";

    String barberName = currentUsername == 'jordan_smith'
        ? "Jordan Smith"
        : "Alex Rivera";

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh:
                    fetchVisualQueue, // Tarik ke bawah jika ingin memaksa refresh manual
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- HEADER JALUR KURSI ---
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'VISUALISASI ANTREAN',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Jalur Kursi: $barberName',
                            style: TextStyle(
                              color: _accentColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),

                      // --- 1. KURSI POTONG (ACTIVE) ---
                      const Text(
                        'KURSI POTONG (ACTIVE)',
                        style: TextStyle(
                          color: Colors.white60,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: _cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _activeCustomer != null
                                ? _accentColor.withOpacity(0.8)
                                : _borderUnselected,
                            width: _activeCustomer != null ? 1.5 : 1,
                          ),
                        ),
                        child: _activeCustomer != null
                            ? Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _accentColor.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.chair_alt_rounded,
                                      color: _accentColor,
                                      size: 30,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _activeCustomer['name'] ??
                                              'Pelanggan',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Sedang memotong: ${_activeCustomer['service'] ?? ""}',
                                          style: const TextStyle(
                                            color: Colors.greenAccent,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  CircleAvatar(
                                    backgroundColor: _accentColor,
                                    radius: 16,
                                    child: const Icon(
                                      Icons.star_rounded,
                                      color: Colors.black,
                                      size: 18,
                                    ),
                                  ),
                                ],
                              )
                            : const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  child: Text(
                                    'Kursi kosong. Belum ada pelanggan dipanggil.',
                                    style: TextStyle(
                                      color: Colors.white30,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: 30),

                      // --- 2. SOFA TUNGGU (HORIZONTAL FIFO) ---
                      const Text(
                        'RUANG TUNGGU / SOFA (NEXT IN LINE)',
                        style: TextStyle(
                          color: Colors.white60,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _waitingCustomers.isEmpty
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                color: _cardColor.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: _borderUnselected),
                              ),
                              child: const Center(
                                child: Text(
                                  'Sofa kosong. Semua antrean sudah diproses! 🎉',
                                  style: TextStyle(
                                    color: Colors.white24,
                                    fontSize: 13,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : SizedBox(
                              height: 110,
                              child: ListView.builder(
                                itemCount: _waitingCustomers.length,
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemBuilder: (context, index) {
                                  final currentWaiting =
                                      _waitingCustomers[index];
                                  return Row(
                                    children: [
                                      Container(
                                        width: 140,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: _cardColor.withOpacity(0.6),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: _borderUnselected,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            CircleAvatar(
                                              backgroundColor:
                                                  _borderUnselected,
                                              radius: 14,
                                              child: Text(
                                                "${index + 1}", // Menampilkan nomor urut tunggu di sofa
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              currentWaiting['name'] ??
                                                  'Pelanggan',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Tambahkan panah penunjuk arah antrean kecuali di item terakhir
                                      if (index != _waitingCustomers.length - 1)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Icon(
                                            Icons.arrow_forward_rounded,
                                            color: _accentColor.withOpacity(
                                              0.4,
                                            ),
                                            size: 20,
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
