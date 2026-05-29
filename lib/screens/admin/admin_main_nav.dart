import 'package:flutter/material.dart';
import 'admin_home_screen.dart';
import 'queue_visual_screen.dart';
import 'admin_profile_screen.dart';

class AdminMainNav extends StatefulWidget {
  const AdminMainNav({Key? key}) : super(key: key);

  @override
  State<AdminMainNav> createState() => _AdminMainNavState();
}

class _AdminMainNavState extends State<AdminMainNav> {
  int _selectedIndex = 0;

  // List halaman untuk sisi Barber / Admin
  final List<Widget> _pages = [
    const AdminHomeScreen(), // Index 0: List orderan masuk & manajemen status
    const QueueVisualScreen(), // Index 1: Tampilan nomor antrean live (Monitor TV)
    const AdminProfileScreen(), // Index 2: Pengaturan akun / performa barber
  ];

  // --- PALET WARNA BARBERIN ---
  final Color _bgColorTop = const Color(0xFF0D1B3E);
  final Color _bgColorBottom = const Color(0xFF070A14);
  final Color _navBgColor = const Color(0xFF0D1B3E);
  final Color _accentColor = const Color(0xFFE5BA42);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. BACKGROUND GRADASI TERPUSAT (SINKRON DENGAN THEMA USER)
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_bgColorTop, _bgColorBottom],
              ),
            ),
          ),

          // Menampilkan halaman aktif admin di atas background
          _pages[_selectedIndex],

          // 2. CAPSULE FLOATING NAV BAR KHAS ADMIN BARBERIN
          Positioned(
            left: 20,
            right: 20,
            bottom: 25,
            child: Container(
              height: 75,
              decoration: BoxDecoration(
                color: _navBgColor.withOpacity(0.85),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _accentColor.withOpacity(0.2),
                  width: 1.5,
                ), // Border Emas tipis ala Barberin Premium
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
                  _buildNavItem(
                    Icons.dashboard_customize_outlined,
                    'Manajemen',
                    0,
                  ),
                  _buildNavItem(Icons.tv_rounded, 'Monitor TV', 1),
                  _buildNavItem(
                    Icons.admin_panel_settings_outlined,
                    'Profil Admin',
                    2,
                  ),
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
        // Semua menu admin berjalan normal mengganti halaman di tempat (Smooth Swapping)
        setState(() {
          _selectedIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? _accentColor : Colors.white54,
            size: 26,
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? _accentColor : Colors.white38,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
