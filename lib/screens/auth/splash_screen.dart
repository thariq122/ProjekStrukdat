import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key})
    : super(key: key); // 🌟 Perbaikan penulisan key

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// 🌟 Menggunakan SingleTickerProviderStateMixin untuk menangani animasi scale & fade yang mulus
class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  Timer?
  _navTimer; // 🌟 Disimpan ke variabel agar bisa di-dispose (mencegah memory leak)

  @override
  void initState() {
    super.initState();

    // 🎬 SETUP CONTROLLER ANIMASI
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 1800,
      ), // Durasi total animasi masuk
    );

    // 1. Animasi Memudar (Fade In)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(
          0.0,
          0.6,
          curve: Curves.easeIn,
        ), // Muncul duluan di awal
      ),
    );

    // 2. Animasi Membesar Halus (Scale)
    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(
          0.0,
          0.8,
          curve: Curves.easeOutBack,
        ), // Efek memantul mewah di akhir
      ),
    );

    // Jalankan animasi logo
    _animationController.forward();

    // 🕒 TIMER NAVIGASI (Pindah ke Login setelah 3.5 detik agar puas lihat animasinya)
    _navTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  void dispose() {
    _animationController
        .dispose(); // Wajib di-dispose biar HP user ga boros RAM
    _navTimer?.cancel(); // Batalkan timer jika user keburu menutup aplikasi
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Gradient mewah Barberin (Sama dengan Login Screen)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1B3E), Color(0xFF070A14)],
          ),
        ),
        child: Stack(
          children: [
            // --- LOGO + TEXT TAGLINE (CENTER) ---
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Column(
                      mainAxisSize:
                          MainAxisSize.min, // Agar column pas di tengah layar
                      children: [
                        // 1. Logo Utama
                        Image.asset(
                          'assets/images/logo_barberin.png',
                          width:
                              240, // Ukuran di-lock agar presisi di semua layar
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 20),

                        // 2. Tagline Barbershop Baru 🌟
                        const Text(
                          'PREMIUM BARBER EXPERIENCE',
                          style: TextStyle(
                            color: Color(
                              0xFFE5BA42,
                            ), // Warna Gold khas Barberin
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing:
                                4.0, // Memberikan jarak antar huruf biar estetik
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Rapih, Berkelas, & Percaya Diri.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // --- LOADING INDICATOR + TEXT LOADING (BOTTOM) ---
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFE5BA42),
                      ),
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Aplikasi sedang memuat...',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
