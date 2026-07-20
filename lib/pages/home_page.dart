import 'package:flutter/material.dart';
import 'login_admin.dart';
import 'login_anggota.dart';
import 'login_atasan.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND FULL
          Positioned.fill(
            child: Image.asset('lib/assets/background.jpeg', fit: BoxFit.cover),
          ),

          // OVERLAY GELAP
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.28)),
          ),

          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 2),
                  child: Column(
                    children: [
                      // LOGO PRESISI
                      Align(
                        alignment: Alignment.topLeft,
                        child: Image.asset(
                          'lib/assets/Presisi.png',
                          width: 145,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // CARD
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(
                          minHeight: MediaQuery.of(context).size.height * 0.62,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 26,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.74),
                          borderRadius: BorderRadius.circular(36),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // LOGO
                            Image.asset('lib/assets/logo.png', width: 100),

                            const SizedBox(height: 12),

                            // TITLE
                            Text(
                              'SiLapor',
                              style: TextStyle(
                                fontSize: width * 0.12,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1D1B26),
                              ),
                            ),

                            const SizedBox(height: 2),

                            Text(
                              'Bid TIK Polda Sumsel',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: width * 0.045,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1D1B26),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // DESKRIPSI
                            const Text(
                              'Aplikasi Pelaporan Kegiatan Harian\n'
                              'Terintegrasi Bidang Teknologi\n'
                              'Informasi dan Komunikasi\n'
                              'POLDA Sumatera Selatan',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),

                            const SizedBox(height: 60),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 140,
                                  height: 52,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black,
                                      foregroundColor: Colors.white,
                                      elevation: 8,
                                      shadowColor: Colors.black26,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const LoginAdminPage(),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'Admin Login',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                SizedBox(
                                  width: 140,
                                  height: 52,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFC107),
                                      foregroundColor: Colors.black,
                                      elevation: 8,
                                      shadowColor: Colors.black26,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const LoginAnggotaPage(),
                                        ),
                                      );
                                    },
                                    child: const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'Anggota Login',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // BUTTON ATASAN
                            SizedBox(
                              width: 175,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE6D89B),
                                  foregroundColor: Colors.black,
                                  elevation: 7,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LoginAtasanPage(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Atasan Login',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
