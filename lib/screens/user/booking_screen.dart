import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class BookingScreen extends StatefulWidget {
  final String userId; // 🌟 Tambahan parameter untuk menampung ID User
  final String username; // 🌟 Tambahan parameter untuk menampung Nama User

  const BookingScreen({
    Key? key,
    required this.userId, // 🌟 Wajib diisi saat pindah ke halaman ini
    required this.username, // 🌟 Wajib diisi saat pindah ke halaman ini
  }) : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _currentStep = 1;

  // ⚠️ UBAH IP INI PAKAI IP LAPTOP KAMU YANG ADA DI CMD (ipconfig)
  final String _baseUrl = "http://localhost/api_barber";

  // State Data dari Server
  List<dynamic> _services = [];
  List<dynamic> _barbersData = [];
  bool _isLoading = true;
  String _errorMessage = '';

  // State Pilihan Pelanggan
  String? _selectedService;
  String? _selectedServicePrice;
  String? _selectedDuration;
  String? _selectedDate;
  String? _selectedTime;
  String? _selectedBarber;

  // --- PALET WARNA BARBERIN ---
  final Color _bgColor = const Color(0xFF0B1530);
  final Color _cardColor = const Color(0xFF14224B);
  final Color _accentColor = const Color(0xFFE5BA42);
  final Color _borderUnselected = const Color(0xFF1F3267);

  // --- DATA FIXED (TANGGAL & JAM) ---
  final List<Map<String, String>> _dates = [
    {'day': 'SEN', 'num': '23'},
    {'day': 'SEL', 'num': '24'},
    {'day': 'RAB', 'num': '25'},
    {'day': 'KAM', 'num': '26'},
    {'day': 'JUM', 'num': '27'},
  ];

  final List<String> _morningTimes = ['09:00', '09:45', '10:30', '11:15'];
  final List<String> _afternoonTimes = [
    '13:00',
    '14:00',
    '15:30',
    '16:15',
    '17:00',
    '18:00',
  ];
  final List<String> _eveningTimes = [
    '19:00',
    '19:45',
    '20:30',
    '21:15',
    '22:00',
  ];

  @override
  void initState() {
    super.initState();
    _fetchBookingData();
  }

  // Ambil data dari MySQL via PHP
  Future<void> _fetchBookingData() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/get_booking_data.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _services = data['services'];
            _barbersData = data['barbers'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = 'Gagal memuat data dari server';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Server error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Koneksi gagal. Cek Wi-Fi atau IP Server! ($e)';
        _isLoading = false;
      });
    }
  }

  // Kirim data booking antrean ke MySQL via PHP dengan Validasi Jam Bentrok
  Future<void> _submitBooking() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/create_booking.php'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "user_id":
              widget.userId, // 🌟 SEKARANG SUDAH DINAMIS MENGGUNAKAN DATA LOGIN
          "nama_pelanggan": widget
              .username, // 🌟 SEKARANG SUDAH DINAMIS MENGGUNAKAN DATA LOGIN
          "service_id": _selectedService,
          "barber_id": _selectedBarber,
          "booking_date": _selectedDate,
          "booking_time": _selectedTime,
        }),
      );

      final result = json.decode(response.body);
      setState(() => _isLoading = false);

      // --- 🟢 KONDISI 1: SUKSES ---
      if (result['status'] == 'success') {
        _showSnackBar(
          'Booking Berhasil! No Antrean Anda: ${result['queue_number']}',
          isSuccess: true,
        );
        Navigator.of(context).pop();
      }
      // --- 🚨 KONDISI 2: JADWAL BENTROK / SUDAH DI-BOOKING ---
      else if (result['status'] == 'already_booked') {
        _showJadwalPenuhDialog(result['message']);
      }
      // --- 🔴 KONDISI 3: EROR LAINNYA ---
      else {
        _showSnackBar('Gagal: ${result['message']}');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Terjadi kesalahan koneksi: $e');
    }
  }

  // MEMUNCULKAN DIALOG DESIGN ELEGAN KHAS BARBERIN JIKA SLOT PENUH
  void _showJadwalPenuhDialog(String serverMessage) {
    showDialog(
      context: context,
      barrierDismissible: false, // User wajib klik tombol untuk menutup
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: _cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: _accentColor.withOpacity(0.5),
              width: 1.5,
            ), // Menggunakan side & BorderSide
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: _accentColor, size: 28),
              const SizedBox(width: 10),
              const Text(
                'Jadwal Penuh',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Text(
            serverMessage,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              onPressed: () {
                Navigator.pop(context); // Tutup dialog
                setState(() {
                  _currentStep =
                      2; // Otomatis mundur ke Step 2 (Pilih Waktu) agar bisa pilih jam lagi
                });
              },
              child: Text(
                'Pilih Jam Lain',
                style: TextStyle(
                  color: _accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isSuccess ? _accentColor : Colors.redAccent,
        content: Text(
          message,
          style: TextStyle(
            color: isSuccess ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (_currentStep > 1) {
          setState(() => _currentStep--);
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: _bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (_currentStep > 1) {
                setState(() => _currentStep--);
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            _getAppBarTitle(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 20.0),
              child: Center(
                child: Text(
                  'Step 0$_currentStep/04',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: _buildProgressBar(),
          ),
        ),
        body: SafeArea(
          child: _isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(_accentColor),
                  ),
                )
              : _errorMessage.isNotEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      _errorMessage,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.all(20.0),
                        child: _buildStepContent(),
                      ),
                    ),
                    _buildBottomActionBar(),
                  ],
                ),
        ),
      ),
    );
  }

  String _getAppBarTitle() {
    if (_currentStep == 1) return 'Pilih Layanan';
    if (_currentStep == 2) return 'Pilih Waktu';
    if (_currentStep == 3) return 'Pilih Barber';
    return 'Konfirmasi Pemesanan';
  }

  Widget _buildProgressBar() {
    return Container(
      width: double.infinity,
      height: 3,
      color: Colors.white.withOpacity(0.05),
      child: Row(
        children: [
          Expanded(
            flex: _currentStep,
            child: Container(color: _accentColor),
          ),
          Expanded(flex: 4 - _currentStep, child: const SizedBox()),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 1:
        return _buildStepService();
      case 2:
        return _buildStepTime();
      case 3:
        return _buildStepBarber();
      case 4:
        return _buildStepSummary();
      default:
        return const SizedBox();
    }
  }

  // ================= STEP 1 =================
  Widget _buildStepService() {
    final haircuts = _services
        .where((element) => element['category'] == 'Haircuts')
        .toList();
    final beardShave = _services
        .where((element) => element['category'] == 'Beard & Shave')
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSubHeader(Icons.content_cut, 'Haircuts'),
        if (haircuts.isEmpty)
          const Text(
            "Tidak ada layanan haircuts",
            style: TextStyle(color: Colors.white30),
          )
        else
          ...haircuts.map((item) => _buildServiceCard(item)).toList(),

        const SizedBox(height: 25),
        _buildSubHeader(Icons.face, 'Beard & Shave'),
        if (beardShave.isEmpty)
          const Text(
            "Tidak ada layanan beard & shave",
            style: TextStyle(color: Colors.white30),
          )
        else
          ...beardShave.map((item) => _buildServiceCard(item)).toList(),
      ],
    );
  }

  Widget _buildServiceCard(Map<String, dynamic> item) {
    bool isSelected = _selectedService == item['name'];
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedService = item['name'];
          _selectedServicePrice = "Rp " + item['price'].toString();
          _selectedDuration = item['duration'].toString();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _accentColor : _borderUnselected,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/${item['img']}',
              width: 55,
              height: 55,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(
                width: 55,
                height: 55,
                color: _borderUnselected,
                child: const Icon(Icons.image, color: Colors.white30),
              ),
            ),
          ),
          title: Text(
            item['name'],
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          subtitle: Row(
            children: [
              const Icon(Icons.access_time, color: Colors.white60, size: 14),
              const SizedBox(width: 4),
              Text(
                item['duration'].toString(),
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Rp ${item['price']}",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 10),
              Radio<String>(
                value: item['name'],
                groupValue: _selectedService,
                activeColor: _accentColor,
                onChanged: (val) {
                  setState(() {
                    _selectedService = val;
                    _selectedServicePrice = "Rp " + item['price'].toString();
                    _selectedDuration = item['duration'].toString();
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= STEP 2 =================
  Widget _buildStepTime() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSubHeader(Icons.calendar_today, 'Pilih Tanggal'),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _dates.length,
            itemBuilder: (context, index) {
              String dateString =
                  '${_dates[index]['day']} ${_dates[index]['num']}';
              bool isSelected = _selectedDate == dateString;
              return GestureDetector(
                onTap: () => setState(() => _selectedDate = dateString),
                child: Container(
                  width: 65,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? _accentColor : _cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? _accentColor : _borderUnselected,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _dates[index]['day']!,
                        style: TextStyle(
                          color: isSelected ? Colors.black87 : Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _dates[index]['num']!,
                        style: TextStyle(
                          color: isSelected ? Colors.black : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 25),
        _buildSubHeader(Icons.wb_sunny_outlined, 'Pagi'),
        _buildTimeGrid(_morningTimes),
        const SizedBox(height: 25),
        _buildSubHeader(Icons.wb_twilight, 'Siang/Sore'),
        _buildTimeGrid(_afternoonTimes),
        const SizedBox(height: 25),
        _buildSubHeader(Icons.nights_stay_outlined, 'Malam'),
        _buildTimeGrid(_eveningTimes),
      ],
    );
  }

  Widget _buildTimeGrid(List<String> times) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: times.length,
      itemBuilder: (context, index) {
        bool isSelected = _selectedTime == times[index];
        return GestureDetector(
          onTap: () => setState(() => _selectedTime = times[index]),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : _cardColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? Colors.white : _borderUnselected,
              ),
            ),
            child: Center(
              child: Text(
                times[index],
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ================= STEP 3 =================
  Widget _buildStepBarber() {
    if (_barbersData.isEmpty) {
      return const Center(
        child: Text(
          "Tidak ada Barber tersedia",
          style: TextStyle(color: Colors.white30),
        ),
      );
    }
    return Column(
      children: _barbersData.map((barber) {
        bool isSelected = _selectedBarber == barber['name'];
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? _accentColor : _borderUnselected,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: _borderUnselected,
                  child: Stack(
                    children: [
                      Image.asset(
                        'assets/images/${barber['img']}',
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const Center(
                          child: Icon(
                            Icons.person,
                            size: 70,
                            color: Colors.white24,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 15,
                        bottom: 15,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.star, color: _accentColor, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  barber['rating'].toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              barber['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              barber['role'],
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        barber['quote'] ?? 'Ready to style your hair.',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected
                            ? _accentColor
                            : _borderUnselected,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () =>
                          setState(() => _selectedBarber = barber['name']),
                      child: Text(
                        isSelected ? 'Terpilih' : 'Pilih',
                        style: TextStyle(
                          color: isSelected ? Colors.black : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ================= STEP 4 =================
  Widget _buildStepSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Icon(
            Icons.check_circle_outline_rounded,
            color: _accentColor,
            size: 70,
          ),
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'Tinggal Selangkah Lagi!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 30),
        const Text(
          'DETAIL PESANAN',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const Divider(color: Colors.white12),
        _buildSummaryRow('Layanan', _selectedService ?? '-'),
        _buildSummaryRow('Durasi', _selectedDuration ?? '-'),
        _buildSummaryRow('Stylist', _selectedBarber ?? '-'),
        _buildSummaryRow(
          'Jadwal',
          '${_selectedDate ?? '-'} • ${_selectedTime ?? '-'}',
        ),
        const Divider(color: Colors.white12),
        _buildSummaryRow(
          'Total Biaya',
          _selectedServicePrice ?? '-',
          isPrice: true,
        ),
        const SizedBox(height: 35),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: _accentColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _accentColor.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: _accentColor, size: 24),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  'Pembayaran langsung dilakukan di tempat kasir setelah proses potong rambut selesai.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isPrice = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(
              color: isPrice ? _accentColor : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: isPrice ? 18 : 14,
            ),
          ),
        ],
      ),
    );
  }

  // ================= BOTTOM ACTION BAR =================
  Widget _buildBottomActionBar() {
    bool canContinue = _isStepValid();
    String currentLabel = 'Silakan pilih layanan';
    if (_currentStep == 1 && _selectedService != null)
      currentLabel = _selectedService!;
    if (_currentStep == 2)
      currentLabel = _selectedTime != null
          ? '${_selectedDate ?? ''} pukul ${_selectedTime!}'
          : 'Pilih waktu pengerjaan';
    if (_currentStep == 3)
      currentLabel = _selectedBarber != null
          ? 'Stylist: $_selectedBarber'
          : 'Pilih expert barber';
    if (_currentStep == 4) currentLabel = 'Bayar di tempat langsung';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _bgColor,
        border: const Border(
          top: BorderSide(color: Colors.white12, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _currentStep == 4 ? 'Metode Pembayaran' : 'Pilihan aktif',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  currentLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canContinue ? _accentColor : Colors.white12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
              elevation: 0,
            ),
            onPressed: canContinue ? _onNextPressed : null,
            child: Row(
              children: [
                Text(
                  _currentStep == 4 ? 'Konfirmasi Antrean' : 'Lanjutkan',
                  style: TextStyle(
                    color: canContinue ? Colors.black : Colors.white38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: canContinue ? Colors.black : Colors.white38,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isStepValid() {
    if (_currentStep == 1) return _selectedService != null;
    if (_currentStep == 2)
      return _selectedDate != null && _selectedTime != null;
    if (_currentStep == 3) return _selectedBarber != null;
    return true;
  }

  void _onNextPressed() {
    if (_currentStep < 4) {
      setState(() => _currentStep++);
    } else {
      _submitBooking();
    }
  }

  Widget _buildSubHeader(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: _accentColor, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
