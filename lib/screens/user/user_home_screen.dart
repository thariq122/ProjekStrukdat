import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({Key? super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    String username = authProvider.username ?? 'Pelanggan';

    return Scaffold(
      backgroundColor: Colors
          .transparent, // Transparan agar gradasi dari MainNav menembus ke sini
      body: SafeArea(
        child: SingleChildScrollView(
          physics:
              const BouncingScrollPhysics(), // Efek pantulan iOS yang smooth saat di-scroll
          padding: const EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            top: 15.0,
            bottom: 120.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LOGO BARBERIN KUSTOM KAMU
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/logo_barberin.png',
                    height: 40,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback jika asset logo belum terdaftar
                      return const Text(
                        'BARBERIN',
                        style: TextStyle(
                          color: Color(0xFFE5BA42),
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      );
                    },
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications,
                      color: Color(0xFFE5BA42),
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // DATA SAPAAN DINAMIS
              const Text(
                'Selamat Datang,',
                style: TextStyle(color: Colors.white60, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                username,
                style: const TextStyle(
                  fontFamily: 'Playfair Display',
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 20),

              // CARD LOYALTY STATUS (GOLD MEMBER) - PREMIUM STYLE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(
                    0xFF151821,
                  ), // Latar belakang card gelap solid mewah
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.05),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LOYALTY STATUS',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.stars_rounded,
                                  color: Colors.white.withOpacity(0.8),
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'GOLD MEMBER',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'POINTS',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '2,450',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Indikator Progress Bar Ke Platinum Tier
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value:
                            2450 /
                            3000, // Kalkulasi progress bar (contoh maks 3000 poin)
                        backgroundColor: Colors.white.withOpacity(0.08),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white70,
                        ),
                        minHeight: 4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '550 points until Platinum tier',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 35),

              // SEKSI FEATURED SERVICES
              const Text(
                'Featured Services',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 15),

              // LIST LAYANAN HORIZONTAL (Bisa di-geser dengan animasi mantul)
              SizedBox(
                height: 250,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics:
                      const BouncingScrollPhysics(), // Animasi geser premium
                  children: [
                    _buildFeaturedCard(
                      'Classic Cut (Adult)',
                      '45 Mins',
                      'Rp 45.000',
                      'MOST POPULAR',
                      const Color(0xFFE5BA42),
                      'assets/images/cut1.jpg',
                    ),
                    const SizedBox(width: 15),
                    _buildFeaturedCard(
                      'Junior Cut (Kids)',
                      '30 Mins',
                      'Rp 35.000',
                      'YOUNGSTERS',
                      Colors.blueAccent,
                      'assets/images/cut2.jpg',
                    ),
                    const SizedBox(width: 15),
                    _buildFeaturedCard(
                      'Beard Trim & Shave',
                      '25 Mins',
                      'Rp 25.000',
                      'GENTLEMAN',
                      Colors.tealAccent,
                      'assets/images/cut3.jpg',
                    ),
                    const SizedBox(width: 15),
                    _buildFeaturedCard(
                      'Mullet Hairstyle',
                      '35 Mins',
                      'Rp 40.000',
                      'RELAXING',
                      Colors.purpleAccent,
                      'assets/images/cut4.jpg',
                    ),
                    const SizedBox(width: 15),
                    _buildFeaturedCard(
                      'Premium Coloring',
                      '90 Mins',
                      'Rp 120.000',
                      'TRENDY',
                      Colors.orangeAccent,
                      'assets/images/cut5.jpg',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 35),

              // PANEL LIVE INDIKATOR ANTREAN TRANSPARAN MEWAH
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5BA42).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.hourglass_empty,
                        color: Color(0xFFE5BA42),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 15),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Estimasi: 15 Menit lagi',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '● LIVE',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '2 pelanggan sedang dalam antrean',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white30,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(
    String title,
    String duration,
    String price,
    String badgeText,
    Color accentColor,
    String imagePath,
  ) {
    return Container(
      width: 190,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KOTAK GAMBAR DENGAN CLIPRRECT AGAR MENGIKUTI CURVE CARD
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.02),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(
                      Icons.content_cut,
                      color: const Color(0xFFE5BA42).withOpacity(0.2),
                      size: 40,
                    ),
                  );
                },
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      duration,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      price,
                      style: const TextStyle(
                        color: Color(0xFFE5BA42),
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
    );
  }
}
