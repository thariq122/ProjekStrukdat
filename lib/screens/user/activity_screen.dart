import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ActivityScreen extends StatefulWidget {
  // 🌟 SEKARANG SUDAH MEMILIKI CONSTRUCTOR UNTUK MENERIMA USER ID DARI USERMAINNAV
  final String userId;

  const ActivityScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ⚠️ SESUAIKAN DENGAN IP LAPTOP KAMU DAN FOLDER API_BARBER
  final String _baseUrl = "http://localhost/api_barber";

  // State Manajemen Data API (Antrean Aktif)
  bool _isLoadingActive = true;
  bool _hasActiveBooking = false;
  int _sisaAntrean = 0;
  String _currentShopQueue = '0';
  String _userQueueNumber = '#00';
  Map<String, dynamic> _detailBooking = {};

  // State Manajemen Data API (Riwayat)
  bool _isLoadingHistory = true;
  List<dynamic> _historyList = [];

  // --- PALET WARNA BARBERIN ---
  final Color _bgColor = const Color(0xFF0B1530);
  final Color _cardColor = const Color(0xFF14224B);
  final Color _accentColor = const Color(0xFFE5BA42);
  final Color _borderUnselected = const Color(0xFF1F3267);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Ambil data langsung saat halaman pertama kali dibuka
    _fetchActiveQueue();
    _fetchHistoryQueue();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- FUNGSI 1: AMBIL DATA ANTREAN AKTIF ---
  Future<void> _fetchActiveQueue() async {
    if (!mounted) return;
    setState(() => _isLoadingActive = true);

    // 🌟 MENGGUNAKAN DATA DIKIRIM LANGSUNG DARI NAVIGASI UTAMA (ANTI-BUG)
    String currentUserId = widget.userId;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/get_active_queue.php?user_id=$currentUserId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _hasActiveBooking = data['has_booking'];
            _currentShopQueue = data['current_shop_queue'].toString();

            if (_hasActiveBooking) {
              _userQueueNumber = data['user_queue_number'].toString();
              _sisaAntrean = data['sisa_antrean'];
              _detailBooking = data['detail'];
            }
            _isLoadingActive = false;
          });
        } else {
          setState(() => _isLoadingActive = false);
        }
      } else {
        setState(() => _isLoadingActive = false);
      }
    } catch (e) {
      setState(() => _isLoadingActive = false);
      debugPrint("Gagal mengambil data antrean aktif: $e");
    }
  }

  // --- FUNGSI 2: AMBIL DATA RIWAYAT DARI DATABASE ---
  Future<void> _fetchHistoryQueue() async {
    if (!mounted) return;
    setState(() => _isLoadingHistory = true);

    // 🌟 MENGGUNAKAN DATA DIKIRIM LANGSUNG DARI NAVIGASI UTAMA (ANTI-BUG)
    String currentUserId = widget.userId;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/get_history_queue.php?user_id=$currentUserId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _historyList = data['data'];
            _isLoadingHistory = false;
          });
        } else {
          setState(() => _isLoadingHistory = false);
        }
      } else {
        setState(() => _isLoadingHistory = false);
      }
    } catch (e) {
      setState(() => _isLoadingHistory = false);
      debugPrint("Gagal mengambil data riwayat: $e");
    }
  }

  // Jalankan reload barengan saat user menarik layar (pull-to-refresh)
  Future<void> _handleRefreshAll() async {
    await _fetchActiveQueue();
    await _fetchHistoryQueue();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Aktivitas Cukur',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: _accentColor,
          labelColor: _accentColor,
          unselectedLabelColor: Colors.white38,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          tabs: const [
            Tab(text: 'Antrean Aktif'),
            Tab(text: 'Riwayat'),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: _accentColor,
        backgroundColor: _cardColor,
        onRefresh: _handleRefreshAll,
        child: TabBarView(
          controller: _tabController,
          children: [
            _isLoadingActive
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(_accentColor),
                    ),
                  )
                : _buildActiveQueueTab(),
            _isLoadingHistory
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(_accentColor),
                    ),
                  )
                : _buildHistoryTab(),
          ],
        ),
      ),
    );
  }

  // ================= TAB 1: ANTREAN AKTIF =================
  Widget _buildActiveQueueTab() {
    if (!_hasActiveBooking) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.assignment_late_outlined,
                  size: 65,
                  color: Colors.white12,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Belum ada antrean aktif',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Silakan lakukan booking terlebih dahulu.',
                  style: TextStyle(color: Colors.white38, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LIVE TRACKER STATUS TOKO
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: _accentColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _accentColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.campaign_outlined, color: _accentColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'INFO TOKO: Antrean berjalan saat ini adalah nomor #$_currentShopQueue. Mohon bersiap jika nomor Anda sudah dekat.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),

          // LIVE TICKET CARD
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderUnselected),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Text(
                        'NOMOR ANTREAN ANDA',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _userQueueNumber,
                        style: TextStyle(
                          color: _accentColor,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _sisaAntrean <= 0
                              ? Colors.green.withOpacity(0.2)
                              : Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _sisaAntrean <= 0
                              ? 'Giliran Anda Berikutnya!'
                              : 'Sisa $_sisaAntrean Antrean Lagi',
                          style: TextStyle(
                            color: _sisaAntrean <= 0
                                ? Colors.greenAccent
                                : Colors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Garis Putus-Putus Tiket
                Row(
                  children: List.generate(
                    30,
                    (index) => Expanded(
                      child: Container(
                        color: index % 2 == 0 ? Colors.transparent : _bgColor,
                        height: 2,
                      ),
                    ),
                  ),
                ),

                // Bagian Bawah Tiket
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      _buildTicketRow(
                        'Layanan',
                        _detailBooking['service'] ?? '-',
                      ),
                      _buildTicketRow(
                        'Stylist',
                        _detailBooking['barber'] ?? '-',
                      ),
                      _buildTicketRow(
                        'Jadwal',
                        '${_detailBooking['date'] ?? '-'} • ${_detailBooking['time'] ?? '-'} WIB',
                      ),
                      _buildTicketRow(
                        'Total Biaya',
                        _detailBooking['price'] != null
                            ? "Rp ${formatHarga(_detailBooking['price'])}"
                            : 'Rp 45.000',
                        isPrice: true,
                      ),
                      const Divider(color: Colors.white12, height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.directions_walk,
                            color: Colors.white60,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Status: ${_detailBooking['status'] ?? 'Menunggu'}',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= TAB 2: RIWAYAT =================
  Widget _buildHistoryTab() {
    if (_historyList.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          const Center(
            child: Text(
              'Belum ada riwayat transaksi.',
              style: TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20.0),
      itemCount: _historyList.length,
      itemBuilder: (context, index) {
        final item = _historyList[index];
        final String statusTrans = item['status'] ?? 'Selesai';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderUnselected),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            title: Text(
              item['service'] ?? '-',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Stylist: ${item['barber'] ?? '-'}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  item['date'] ?? '-',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Rp ${formatHarga(item['price'] ?? '45000')}",
                  style: TextStyle(
                    color: _accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusTrans,
                  style: TextStyle(
                    color: statusTrans.toLowerCase() == 'batal'
                        ? Colors.redAccent
                        : Colors.green,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTicketRow(String label, String value, {bool isPrice = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white38, fontSize: 13),
          ),
          Text(
            value,
            style: TextStyle(
              color: isPrice ? _accentColor : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: isPrice ? 15 : 13,
            ),
          ),
        ],
      ),
    );
  }

  String formatHarga(dynamic harga) {
    if (harga == null) return "0";
    String hargaStr = harga.toString();
    if (!hargaStr.startsWith("Rp")) {
      return hargaStr;
    }
    return hargaStr.replaceAll("Rp ", "");
  }
}
