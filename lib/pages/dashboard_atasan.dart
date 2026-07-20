import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'laporan_atasan_page.dart';
import '../services/naive_bayes_service.dart';
import 'hitung_atasan_page.dart';
import 'home_page.dart';

class DashboardAtasan extends StatefulWidget {
  const DashboardAtasan({super.key});

  @override
  State<DashboardAtasan> createState() => _DashboardAtasanState();
}

class _DashboardAtasanState extends State<DashboardAtasan> {
  int selectedIndex = 0;

  void _showDetailLaporan(String docId, Map<String, dynamic> data) {
    final kegiatan = List<Map<String, dynamic>>.from(data['kegiatan'] ?? []);

    final fotoKegiatan = List<String>.from(data['fotoKegiatan'] ?? []);

    print("===== DATA LAPORAN =====");
    print(data);
    print(data['fotoKegiatan']);

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          child: Container(
            padding: const EdgeInsets.all(20),

            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
            ),

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    data['namaUser'] ?? '-',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text('Status: ${data['status']}'),

                  const SizedBox(height: 20),

                  const Text(
                    'Kegiatan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  ...kegiatan.map((item) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bentuk: ${item['bentuk'] ?? '-'}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Waktu: '
                            '${item['jamMulai'] ?? '-'} - '
                            '${item['jamSelesai'] ?? '-'}',
                          ),

                          const SizedBox(height: 10),

                          Text('Lokasi: ${item['lokasi'] ?? '-'}'),

                          const SizedBox(height: 10),

                          Text('Hasil: ${item['hasil'] ?? '-'}'),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  const Text(
                    'Dokumentasi',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  fotoKegiatan.isEmpty
                      ? Container(
                          height: 120,
                          width: double.infinity,

                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(18),
                          ),

                          child: const Center(
                            child: Text('Tidak ada dokumentasi'),
                          ),
                        )
                      : SizedBox(
                          height: 140,

                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: fotoKegiatan.length,

                            itemBuilder: (context, index) {
                              return Container(
                                width: 180,
                                margin: const EdgeInsets.only(right: 10),

                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),

                                  child: Image.network(
                                    fotoKegiatan[index],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                  const SizedBox(height: 24),

                  if (data['status'] == 'pending_atasan')
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),

                            onPressed: () async {
                              final kegiatan = List<Map<String, dynamic>>.from(
                                data['kegiatan'] ?? [],
                              );

                              final hasilKlasifikasi =
                                  await NaiveBayesService.classifyLaporan(
                                    kegiatan,
                                  );

                              await FirebaseFirestore.instance
                                  .collection('laporan')
                                  .doc(docId)
                                  .update({
                                    'status': 'validated',

                                    'validatedAt': FieldValue.serverTimestamp(),

                                    'hasilKlasifikasi': hasilKlasifikasi,
                                  });

                              if (context.mounted) {
                                Navigator.pop(context);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Laporan berhasil divalidasi',
                                    ),
                                  ),
                                );
                              }
                            },

                            child: const Text('Approve'),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),

                            onPressed: () {
                              _showRevisionDialog(docId);
                            },

                            child: const Text('Revision'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRevisionDialog(String docId) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text('Catatan Revisi'),

          content: TextField(
            controller: controller,
            maxLines: 4,

            decoration: InputDecoration(
              hintText: 'Masukkan catatan revisi...',

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text('Batal'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),

              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('laporan')
                    .doc(docId)
                    .update({
                      'status': 'revision_atasan',

                      'catatanAtasan': controller.text.trim(),
                    });

                Navigator.pop(context);

                Navigator.pop(context);
              },

              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: selectedIndex == 0
          ? AppBar(
              elevation: 0,
              backgroundColor: const Color(0xFFEDE7F6),
              automaticallyImplyLeading: false,
              title: const Text(
                'Dashboard Atasan',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,

      backgroundColor: const Color(0xFFF7F7FA),

      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (selectedIndex == 1) {
              return const LaporanAtasanPage();
            }

            if (selectedIndex == 2) {
              return const HitungAtasanPage();
            }

            if (selectedIndex == 3) {
              return _buildProfilePage();
            }

            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('laporan')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs.where((e) {
                  final data = e.data() as Map<String, dynamic>;

                  final status = data['status'] ?? '';

                  return status == 'pending_atasan' ||
                      status == 'revision_atasan' ||
                      status == 'validated';
                }).toList();

                final latestDocs = docs.take(5).toList();

                final totalLaporan = docs.length;

                final totalPending = docs.where((e) {
                  final data = e.data() as Map<String, dynamic>;

                  return data['status'] == 'pending_atasan';
                }).length;

                final totalValidated = docs.where((e) {
                  final data = e.data() as Map<String, dynamic>;

                  return data['status'] == 'validated';
                }).length;

                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),

                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF111827), Color(0xFF1F2937)],
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 18,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                'Dashboard Monitoring',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 15,
                                ),
                              ),

                              const SizedBox(height: 12),

                              FutureBuilder<DocumentSnapshot>(
                                future: FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(FirebaseAuth.instance.currentUser?.uid)
                                    .get(),

                                builder: (context, snapshot) {
                                  String namaAtasan = 'Atasan';

                                  if (snapshot.hasData &&
                                      snapshot.data!.exists) {
                                    final data =
                                        snapshot.data!.data()
                                            as Map<String, dynamic>;

                                    namaAtasan = data['nama'] ?? 'Atasan';
                                  }

                                  return Text(
                                    'Selamat Datang,\n${namaAtasan.toUpperCase()} 👋',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      height: 1.2,
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 12),

                              Text(
                                'Monitoring validasi laporan anggota secara real-time',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          height: 210,
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  totalLaporan.toString(),
                                  'Laporan',
                                  Icons.description_outlined,
                                  const Color(0xFFFF9800),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: _buildStatCard(
                                  totalPending.toString(),
                                  'Pending',
                                  Icons.schedule,
                                  const Color(0xFFFFC107),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: _buildStatCard(
                                  totalValidated.toString(),
                                  'Validated',
                                  Icons.check_circle_outline,
                                  const Color(0xFF4CAF50),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        const Text(
                          'Laporan Terbaru',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        ...latestDocs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(18),

                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),

                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: const Color(0xFFF4BF18),

                                  child: Text(
                                    (data['namaUser'] ?? 'A')
                                        .toString()
                                        .substring(0, 1)
                                        .toUpperCase(),

                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        data['namaUser'] ?? '-',
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(
                                        data['status'] ?? '-',
                                        style: TextStyle(
                                          color: data['status'] == 'validated'
                                              ? Colors.green
                                              : Colors.orange,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                InkWell(
                                  onTap: () {
                                    _showDetailLaporan(doc.id, data);
                                  },

                                  child: Container(
                                    padding: const EdgeInsets.all(10),

                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(14),
                                    ),

                                    child: const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),

      /// FOOTER
      bottomNavigationBar: Container(
        height: 95,
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(35),
            topRight: Radius.circular(35),
          ),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,

          children: [
            _navItem(Icons.home, 'Home', 0),
            _navItem(Icons.description, 'Laporan', 1),
            _navItem(Icons.calculate, 'Hitung', 2),
            _navItem(Icons.person, 'Profile', 3),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(
            icon,
            size: 26,
            color: isSelected ? const Color(0xFFF4BF18) : Colors.white70,
          ),

          const SizedBox(height: 5),

          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isSelected ? const Color(0xFFF4BF18) : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String total,
    String title,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Container(
            height: 55,
            width: 55,

            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),

            child: Icon(icon, color: color, size: 28),
          ),

          const SizedBox(height: 12),

          Text(
            total,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,

            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePage() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser?.uid ?? '')
          .snapshots(),

      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>?;

        if (data == null) {
          return const Center(child: Text('Data tidak ditemukan'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              const SizedBox(height: 30),

              CircleAvatar(
                radius: 50,
                backgroundColor: const Color(0xFFF4BF18),

                child: Text(
                  (data['nama'] ?? 'A')
                      .toString()
                      .substring(0, 1)
                      .toUpperCase(),

                  style: const TextStyle(
                    fontSize: 34,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                data['nama'] ?? '-',

                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                data['email'] ?? '-',
                style: TextStyle(color: Colors.grey.shade600),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),

                decoration: BoxDecoration(
                  color: const Color(0xFFF4BF18).withValues(alpha: 0.15),

                  borderRadius: BorderRadius.circular(30),
                ),

                child: Text(
                  (data['role'] ?? '-').toString().toUpperCase(),

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF4BF18),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,

                    padding: const EdgeInsets.symmetric(vertical: 16),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),

                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();

                    if (mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,

                        MaterialPageRoute(builder: (_) => const HomePage()),

                        (route) => false,
                      );
                    }
                  },

                  icon: const Icon(Icons.logout),

                  label: const Text('Logout'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
