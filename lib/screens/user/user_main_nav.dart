import 'package:flutter/material.dart';
import 'user_home_screen.dart';
import 'booking_screen.dart';
import 'activity_screen.dart'; // Import halaman aktivitas/antrean baru
import 'user_profile_screen.dart';

class UserMainNav extends StatefulWidget {
  // 🌟 Menangkap data session login yang dioper dari Screen Login
  final String userId;
  final String username;

  const UserMainNav({Key? key, required this.userId, required this.username})
    : super(key: key);

  @override
  State<UserMainNav> createState() => _UserMainNavState();
}

class _UserMainNavState extends State<UserMainNav> {
  int _selectedIndex = 0;

  // 🌟 SOLUSI TEPAT: Hapus keyword 'final' dan gunakan 'late' agar list halaman bisa dibuat dinamis
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // 🌟 Menginisialisasi halaman di sini agar bisa membaca parameter widget secara akurat
    _pages = [
      const UserHomeScreen(),
      const SizedBox(), // Placeholder index 1 untuk pemicu Navigator ke BookingScreen
      ActivityScreen(
        userId: widget.userId,
      ), // 🌟 SEKARANG USER ID TELAH BERHASIL DIOPER KE HALAMAN ANTREAN!
      const UserProfileScreen(), // Halaman Profile bergeser ke indeks 3
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. BACKGROUND GRADASI TERPUSAT BIAR SINKRON
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0D1B3E), Color(0xFF070A14)],
              ),
            ),
          ),

          // Menampilkan halaman aktif di atas background
          _pages[_selectedIndex],

          // 2. CAPSULE FLOATING NAV BAR BERPACU WARNA NAVY DARK
          Positioned(
            left: 20,
            right: 20,
            bottom: 25,
            child: Container(
              height: 75,
              decoration: BoxDecoration(
                color: const Color(0xFF0D1B3E).withOpacity(0.85),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE5BA42).withOpacity(0.2),
                  width: 1.5,
                ), // Border Emas tipis
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_filled, 'Beranda', 0),
                  _buildNavItem(Icons.calendar_month, 'Booking', 1),
                  _buildNavItem(
                    Icons.confirmation_number_outlined,
                    'Antrean',
                    2,
                  ), // Item Nav Baru
                  _buildNavItem(
                    Icons.person,
                    'Profile',
                    3,
                  ), // Indeks digeser ke 3
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 1) {
          // KHUSUS MENU BOOKING: Buka layar penuh (Full Screen Overlay) menutupi Nav Bar
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookingScreen(
                userId: widget.userId,
                username: widget.username,
              ),
            ),
          ).then((_) {
            // Ketika user sukses/batal booking dari halaman sebelah,
            // Otomatis arahkan fokus langsung ke menu Antrean (index 2)
            // supaya user bisa langsung melihat nomor antreannya yang baru dibuat!
            setState(() {
              _selectedIndex = 2;
            });
          });
        } else {
          // Menu Beranda, Antrean, dan Profile berjalan normal ganti halaman di tempat
          setState(() {
            _selectedIndex = index;
          });
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFFE5BA42) : Colors.white54,
            size: 28,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFFE5BA42) : Colors.white38,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
