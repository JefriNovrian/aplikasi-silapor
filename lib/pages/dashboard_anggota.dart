import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'input_kegiatan_page.dart';
import 'profile_anggota.dart';
import 'riwayat_page.dart';

class DashboardAnggota extends StatelessWidget {
  static const Color primaryColor = Color(0xff6F42C1);

  static const Color goldColor = Color(0xffE4B52C);

  static const Color bgColor = Color(0xffF4F5F7);

  static const double screenPadding = 20;

  static const double cardRadius = 24;

  static const double sectionGap = 26;

  const DashboardAnggota({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xffFFFCF6),

      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('laporan')
              .where('email', isEqualTo: user?.email)
              .snapshots(),

          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data?.docs ?? [];

            final totalLaporan = docs.length;

            final totalPending = docs.where((e) {
              final status = e['status'];

              return status == 'pending_admin' || status == 'pending_atasan';
            }).length;

            final totalRevision = docs.where((e) {
              final status = e['status'];

              return status == 'revision_admin' || status == 'revision_atasan';
            }).length;

            final totalValidated = docs
                .where((e) => e['status'] == 'validated')
                .length;

            final adaLaporan = docs.isNotEmpty;

            docs.sort((a, b) {
              final aTime = a['createdAt'] as Timestamp?;
              final bTime = b['createdAt'] as Timestamp?;

              if (aTime == null || bTime == null) return 0;

              return bTime.compareTo(aTime);
            });

            final laporanTerbaru = adaLaporan
                ? docs.first.data() as Map<String, dynamic>
                : null;

            final kegiatanPertama =
                laporanTerbaru?['kegiatan'] != null &&
                    (laporanTerbaru!['kegiatan'] as List).isNotEmpty
                ? laporanTerbaru['kegiatan'][0]
                : null;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // HEADER
                        FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance
                              .collection('users')
                              .doc(user?.uid)
                              .get(),
                          builder: (context, userSnapshot) {
                            final userData =
                                userSnapshot.data?.data()
                                    as Map<String, dynamic>?;

                            final nama = userData?['nama'] ?? 'Pengguna';
                            final role = userData?['role'] ?? 'anggota';

                            final now = DateTime.now();

                            final bulan = [
                              'Jan',
                              'Feb',
                              'Mar',
                              'Apr',
                              'Mei',
                              'Jun',
                              'Jul',
                              'Agu',
                              'Sep',
                              'Okt',
                              'Nov',
                              'Des',
                            ];

                            final tanggal =
                                '${now.day} ${bulan[now.month - 1]} ${now.year}';

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Selamat Datang 👋',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xff7A7A7A),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      Text(
                                        nama,
                                        style: const TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xff1B1B1B),
                                          letterSpacing: -0.5,
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      Row(
                                        children: [
                                          Icon(
                                            Icons.badge_outlined,
                                            size: 16,
                                            color: Colors.grey.shade600,
                                          ),

                                          const SizedBox(width: 5),

                                          Text(
                                            role.toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xff8A8A8A),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF8F3E7),
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                        color: Color(0xffD4AF37),
                                        size: 20,
                                      ),

                                      const SizedBox(height: 6),

                                      Text(
                                        tanggal,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xff444444),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 30),

                        // MINI INFO
                        const Row(
                          children: [
                            SizedBox(
                              width: 4,
                              height: 28,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xffD4AF37),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(width: 10),

                            Text(
                              'Ringkasan Laporan',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Color(0xff1B1B1B),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          childAspectRatio: 1.55,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,

                          children: [
                            _buildSummaryCard(
                              title: 'Pending',
                              value: totalPending.toString(),
                              icon: Icons.access_time_rounded,
                              iconColor: const Color(0xffD4AF37),
                              lineColor: const Color(0xffD4AF37),
                            ),

                            _buildSummaryCard(
                              title: 'Revisi',
                              value: totalRevision.toString(),
                              icon: Icons.error_outline_rounded,
                              iconColor: Colors.orange,
                              lineColor: Colors.orange,
                            ),

                            _buildSummaryCard(
                              title: 'Validated',
                              value: totalValidated.toString(),
                              icon: Icons.check_circle_outline_rounded,
                              iconColor: Colors.green,
                              lineColor: Colors.green,
                            ),

                            _buildSummaryCard(
                              title: 'Total',
                              value: totalLaporan.toString(),
                              icon: Icons.description_outlined,
                              iconColor: const Color(0xffD4AF37),
                              lineColor: const Color(0xffD4AF37),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // ================= LAPORAN TERBARU =================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                SizedBox(
                                  width: 4,
                                  height: 28,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Color(0xffD4AF37),
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(20),
                                      ),
                                    ),
                                  ),
                                ),

                                SizedBox(width: 10),

                                Text(
                                  'Laporan Terbaru',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xff1B1B1B),
                                  ),
                                ),
                              ],
                            ),

                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RiwayatPage(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Lihat semua',
                                style: TextStyle(
                                  color: Color(0xffD4AF37),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        adaLaporan
                            ? Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.04,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),

                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 74,
                                          height: 74,
                                          decoration: BoxDecoration(
                                            color: const Color(0xffF8F3E7),
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.description_outlined,
                                            color: Color(0xffD4AF37),
                                            size: 34,
                                          ),
                                        ),

                                        const SizedBox(width: 12),

                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                kegiatanPertama?['bentuk'] ??
                                                    '-',
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xff1B1B1B),
                                                ),
                                              ),

                                              const SizedBox(height: 14),

                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.location_on_outlined,
                                                    size: 16,
                                                    color: Colors.black54,
                                                  ),

                                                  const SizedBox(width: 6),

                                                  Expanded(
                                                    child: Text(
                                                      kegiatanPertama?['lokasi'] ??
                                                          '-',
                                                      style: const TextStyle(
                                                        color: Colors.black54,
                                                        fontSize: 15,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              const SizedBox(height: 8),

                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.access_time,
                                                    size: 16,
                                                    color: Colors.black54,
                                                  ),

                                                  const SizedBox(width: 6),

                                                  Text(
                                                    '${kegiatanPertama?['jamMulai'] ?? '-'} - ${kegiatanPertama?['jamSelesai'] ?? '-'}',
                                                    style: const TextStyle(
                                                      color: Colors.black54,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    Text(
                                      kegiatanPertama?['hasil'] ?? '-',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        height: 1.6,
                                        color: Color(0xff444444),
                                      ),
                                    ),

                                    const SizedBox(height: 22),

                                    const Divider(),

                                    const SizedBox(height: 12),

                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor(
                                          laporanTerbaru?['status'],
                                        ),
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Text(
                                        'Status: ${(laporanTerbaru?['status'] ?? '-').toString()}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox(),

                        const SizedBox(height: 34),

                        // ================= AKSI CEPAT =================
                        const Row(
                          children: [
                            SizedBox(
                              width: 4,
                              height: 28,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xffD4AF37),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(width: 10),

                            Text(
                              'Aksi Cepat',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const InputKegiatanPage(),
                                    ),
                                  );
                                },

                                child: Container(
                                  height: 100,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xffF4BF18),
                                        Color(0xffE6BE00),
                                      ],
                                    ),

                                    borderRadius: BorderRadius.circular(24),
                                  ),

                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.add,
                                          color: Color(0xffD4AF37),
                                          size: 32,
                                        ),
                                      ),

                                      const SizedBox(width: 10),

                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Input Kegiatan',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),

                                            SizedBox(height: 4),

                                            Text(
                                              'Tambah laporan harian',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              flex: 5,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RiwayatPage(),
                                    ),
                                  );
                                },

                                child: Container(
                                  height: 110,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),

                                  decoration: BoxDecoration(
                                    color: const Color(0xffFAFAFC),
                                    borderRadius: BorderRadius.circular(24),

                                    border: Border.all(
                                      color: const Color(0xffECE7D9),
                                      width: 1.2,
                                    ),

                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.025),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),

                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF3F1EB),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.history,
                                          size: 20,
                                          color: Color(0xff1B1B1B),
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      const Text(
                                        'Riwayat Laporan',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xff1B1B1B),
                                        ),
                                      ),

                                      const SizedBox(height: 2),

                                      const Text(
                                        'Lihat laporan',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.black54,
                                          fontSize: 8,
                                          height: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),

                // NAVBAR
                Container(
                  height: 84,

                  decoration: const BoxDecoration(
                    color: Color(0xff1E1E2D),

                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                    children: [
                      // HOME
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: const [
                          Icon(
                            Icons.home_rounded,
                            color: Color(0xffD4AF37),
                            size: 30,
                          ),

                          SizedBox(height: 4),

                          Text(
                            'Home',
                            style: TextStyle(
                              color: Color(0xffD4AF37),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),

                      // INPUT
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const InputKegiatanPage(),
                            ),
                          );
                        },

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: const [
                            Icon(
                              Icons.edit_document,
                              color: Colors.white70,
                              size: 30,
                            ),

                            SizedBox(height: 4),

                            Text(
                              'Input',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // RIWAYAT
                      // RIWAYAT
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RiwayatPage(),
                            ),
                          );
                        },

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: const [
                            Icon(
                              Icons.history_rounded,
                              color: Colors.white70,
                              size: 30,
                            ),

                            SizedBox(height: 4),

                            Text(
                              'Riwayat',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // PROFILE
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileAnggotaPage(),
                            ),
                          );
                        },

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: const [
                            Icon(
                              Icons.person_outline,
                              color: Colors.white70,
                              size: 30,
                            ),

                            SizedBox(height: 4),

                            Text(
                              'Profile',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color lineColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Color(0xff1B1B1B),
              ),
            ),

            const SizedBox(height: 6),

            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xff7A7A7A),
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: lineColor,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color statusColor(String? status) {
    switch (status) {
      case 'validated':
        return Colors.green.shade100;

      case 'revision_admin':
        return Colors.red.shade100;

      case 'revision_atasan':
        return Colors.deepOrange.shade100;

      case 'pending_admin':
        return Colors.orange.shade100;

      case 'pending_atasan':
        return Colors.blue.shade100;

      default:
        return Colors.grey.shade200;
    }
  }
}
