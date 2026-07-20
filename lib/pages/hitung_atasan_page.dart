import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/naive_bayes_service.dart';

class HitungAtasanPage extends StatefulWidget {
  const HitungAtasanPage({super.key});

  @override
  State<HitungAtasanPage> createState() => _HitungAtasanPageState();
}

class _HitungAtasanPageState extends State<HitungAtasanPage> {
  String selectedFilter = 'Semua';
  Future<void> _hapusLaporanAnomali(String docId) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Laporan Anomali'),
          content: const Text(
            'Laporan ini akan dihapus permanen dari database. Lanjutkan?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('laporan')
          .doc(docId)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan anomali berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus laporan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _latihDataAnomali(String docId, String kegiatan) async {
    final kategori = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pilih Kategori'),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Operasional'),
                onTap: () {
                  Navigator.pop(context, 'Operasional');
                },
              ),

              ListTile(
                title: const Text('Administratif'),
                onTap: () {
                  Navigator.pop(context, 'Administratif');
                },
              ),

              ListTile(
                title: const Text('Monitoring'),
                onTap: () {
                  Navigator.pop(context, 'Monitoring');
                },
              ),

              ListTile(
                title: const Text('Pelatihan'),
                onTap: () {
                  Navigator.pop(context, 'Pelatihan');
                },
              ),
            ],
          ),
        );
      },
    );

    if (kategori == null) return;

    try {
      await FirebaseFirestore.instance.collection('training_data').add({
        'text': kegiatan,
        'label': kategori,
        'isValid': true,
      });

      final laporanRef = FirebaseFirestore.instance
          .collection('laporan')
          .doc(docId);

      final laporanDoc = await laporanRef.get();

      if (laporanDoc.exists) {
        final data = laporanDoc.data()!;

        final hasilKlasifikasi = List<Map<String, dynamic>>.from(
          data['hasilKlasifikasi'] ?? [],
        );

        for (int i = 0; i < hasilKlasifikasi.length; i++) {
          if (hasilKlasifikasi[i]['kegiatan'] == kegiatan) {
            hasilKlasifikasi[i]['kategori'] = kategori;
          }
        }

        await laporanRef.update({'hasilKlasifikasi': hasilKlasifikasi});
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil ditambahkan ke training data'),
        ),
      );

      await _prosesSemuaLaporan();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal melatih data: $e')));
    }
  }

  Future<void> _prosesSemuaLaporan() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final snapshot = await FirebaseFirestore.instance
          .collection('laporan')
          .where('status', isEqualTo: 'validated')
          .get();

      for (var doc in snapshot.docs) {
        final data = doc.data();

        final kegiatanList = List<Map<String, dynamic>>.from(
          data['kegiatan'] ?? [],
        );

        if (kegiatanList.isEmpty) continue;

        // Perhitungan dengan Naive bayes
        final hasilKlasifikasi = await NaiveBayesService.classifyLaporan(
          kegiatanList,
        );

        await FirebaseFirestore.instance
            .collection('laporan')
            .doc(doc.id)
            .update({'hasilKlasifikasi': hasilKlasifikasi});
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua laporan berhasil diklasifikasi')),
      );
    } catch (e) {
      Navigator.pop(context);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),

      appBar: AppBar(title: const Text('Analisis Kegiatan'), centerTitle: true),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('laporan')
            .where('status', isEqualTo: 'validated')
            .orderBy('validatedAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('Tidak ada data'));
          }

          final allDocs = snapshot.data!.docs;

          final now = DateTime.now();

          final docs = allDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            final validatedAt = (data['validatedAt'] as Timestamp?)?.toDate();

            if (validatedAt == null) {
              return false;
            }

            if (selectedFilter == '7 Hari') {
              return validatedAt.isAfter(now.subtract(const Duration(days: 7)));
            }

            if (selectedFilter == '30 Hari') {
              return validatedAt.isAfter(
                now.subtract(const Duration(days: 30)),
              );
            }

            return true;
          }).toList();

          int operasional = 0;
          int administratif = 0;
          int monitoring = 0;
          int pelatihan = 0;
          int anomali = 0;
          int totalKlasifikasi = 0;

          List<Map<String, dynamic>> allKegiatan = [];
          List<Map<String, dynamic>> laporanAnomali = [];

          Map<String, Map<String, int>> anggotaSummary = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;

            final hasil = List<Map<String, dynamic>>.from(
              data['hasilKlasifikasi'] ?? [],
            );

            for (var item in hasil) {
              final kategori = item['kategori'] ?? 'Tidak Diketahui';

              final isKategoriValid =
                  kategori == 'Operasional' ||
                  kategori == 'Administratif' ||
                  kategori == 'Monitoring' ||
                  kategori == 'Pelatihan';

              if (!isKategoriValid) {
                anomali++;

                final namaUser = data['namaUser'] ?? 'Unknown';

                if (!anggotaSummary.containsKey(namaUser)) {
                  anggotaSummary[namaUser] = {
                    'Operasional': 0,
                    'Administratif': 0,
                    'Monitoring': 0,
                    'Pelatihan': 0,
                    'Anomali': 0,
                    'Score': 0,
                  };
                }

                anggotaSummary[namaUser]!['Anomali'] =
                    (anggotaSummary[namaUser]!['Anomali'] ?? 0) + 1;

                laporanAnomali.add({
                  'docId': doc.id,
                  'namaUser': namaUser,
                  'kegiatan': item['kegiatan'] ?? '-',
                  'kategori': kategori,
                });

                allKegiatan.add({
                  'namaUser': namaUser,
                  'kegiatan': item['kegiatan'],
                  'kategori': kategori,
                });

                continue;
              }

              totalKlasifikasi++;

              if (kategori == 'Operasional') {
                operasional++;
              }

              if (kategori == 'Administratif') {
                administratif++;
              }

              if (kategori == 'Monitoring') {
                monitoring++;
              }

              if (kategori == 'Pelatihan') {
                pelatihan++;
              }

              allKegiatan.add({
                'namaUser': data['namaUser'],
                'kegiatan': item['kegiatan'],
                'kategori': kategori,
              });

              final namaUser = data['namaUser'] ?? 'Unknown';

              if (!anggotaSummary.containsKey(namaUser)) {
                anggotaSummary[namaUser] = {
                  'Operasional': 0,
                  'Administratif': 0,
                  'Monitoring': 0,
                  'Pelatihan': 0,
                  'Anomali': 0,
                  'Score': 0,
                };
              }

              anggotaSummary[namaUser]![kategori] =
                  (anggotaSummary[namaUser]![kategori] ?? 0) + 1;
            }
          }

          // ======================
          // Hitung Score Leaderboard
          // ======================

          List<Map<String, dynamic>> leaderboard = [];

          anggotaSummary.forEach((nama, summary) {
            final score =
                ((summary['Operasional'] ?? 0) * 5) +
                ((summary['Monitoring'] ?? 0) * 5) +
                ((summary['Administratif'] ?? 0) * 5) +
                ((summary['Pelatihan'] ?? 0) * 5) -
                ((summary['Anomali'] ?? 0) * 5);

            summary['Score'] = score;

            leaderboard.add({
              'nama': nama,
              'operasional': summary['Operasional'],
              'monitoring': summary['Monitoring'],
              'administratif': summary['Administratif'],
              'pelatihan': summary['Pelatihan'],
              'anomali': summary['Anomali'],
              'score': score,
            });
          });

          leaderboard.sort(
            (a, b) => (b['score'] as int).compareTo(a['score'] as int),
          );

          for (int i = 0; i < leaderboard.length; i++) {
            leaderboard[i]['rank'] = i + 1;
          }

          for (var anggota in leaderboard) {
            final score = anggota['score'] as int;

            String badge;

            if (score >= 50) {
              badge = 'Teladan';
            } else if (score >= 40) {
              badge = 'Berprestasi';
            } else if (score >= 25) {
              badge = 'Aktif';
            } else {
              badge = 'Perlu Pembinaan';
            }

            anggota['badge'] = badge;
          }

          Map<String, dynamic>? champion;

          if (leaderboard.isNotEmpty) {
            champion = leaderboard.first;
          }

          int platinum = 0;
          int gold = 0;
          int silver = 0;
          int pembinaan = 0;

          for (var anggota in leaderboard) {
            switch (anggota['badge']) {
              case 'Teladan':
                platinum++;
                break;

              case 'Berprestasi':
                gold++;
                break;

              case 'Aktif':
                silver++;
                break;

              default:
                pembinaan++;
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Analisis Kinerja Anggota',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Leaderboard dan analisis laporan anggota',
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 24),

                if (champion != null)
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 34,
                            backgroundColor: Colors.blue.shade700,
                            child: const Icon(
                              Icons.emoji_events,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),

                          const SizedBox(width: 18),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Anggota Terbaik",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  champion['nama'],
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  "Skor : ${champion['score']}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                Text(
                                  champion['badge'],
                                  style: TextStyle(
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                const Text(
                  '🏆 Leaderboard Anggota',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: leaderboard.length,
                  itemBuilder: (context, index) {
                    final anggota = leaderboard[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.grey.shade200),
                      ),

                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                "#${anggota['rank']}",
                                style: TextStyle(
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  anggota['nama'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  anggota['badge'],
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue.shade700,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  "Operasional : ${anggota['operasional']}  •  Monitoring : ${anggota['monitoring']}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                anggota['score'].toString(),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 2),

                              const Text(
                                "Skor",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(
                  height: 52,

                  child: ListView(
                    scrollDirection: Axis.horizontal,

                    children: [
                      _buildFilter('Semua'),

                      _buildFilter('7 Hari'),

                      _buildFilter('30 Hari'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    onPressed: _prosesSemuaLaporan,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),

                    icon: const Icon(Icons.auto_fix_high),

                    label: const Text(
                      'Proses Semua Laporan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.82,

                  children: [
                    _buildCard(
                      'Operasional',
                      operasional.toString(),
                      Icons.engineering,
                    ),

                    _buildCard(
                      'Administratif',
                      administratif.toString(),
                      Icons.folder,
                    ),

                    _buildCard(
                      'Monitoring',
                      monitoring.toString(),
                      Icons.analytics,
                    ),

                    _buildCard('Pelatihan', pelatihan.toString(), Icons.school),

                    _buildCard(
                      'Anomali',
                      anomali.toString(),
                      Icons.warning_amber_rounded,
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'Visualisasi Kategori',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        height: 250,

                        child: PieChart(
                          PieChartData(
                            centerSpaceRadius: 50,
                            sectionsSpace: 4,

                            sections: [
                              PieChartSectionData(
                                value: operasional.toDouble(),
                                color: Colors.blue,
                                title: '$operasional',
                                radius: 60,
                              ),

                              PieChartSectionData(
                                value: administratif.toDouble(),
                                color: Colors.purple,
                                title: '$administratif',
                                radius: 60,
                              ),

                              PieChartSectionData(
                                value: monitoring.toDouble(),
                                color: Colors.orange,
                                title: '$monitoring',
                                radius: 60,
                              ),

                              PieChartSectionData(
                                value: pelatihan.toDouble(),
                                color: Colors.green,
                                title: '$pelatihan',
                                radius: 60,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Wrap(
                        spacing: 12,
                        runSpacing: 12,

                        children: [
                          _buildLegend('Operasional', Colors.blue),

                          _buildLegend('Administratif', Colors.purple),

                          _buildLegend('Monitoring', Colors.orange),

                          _buildLegend('Pelatihan', Colors.green),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'Ringkasan Analisis',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 18),

                      _buildProgressItem(
                        'Operasional',
                        operasional,
                        totalKlasifikasi,
                        Colors.blue,
                      ),

                      _buildProgressItem(
                        'Administratif',
                        administratif,
                        totalKlasifikasi,
                        Colors.purple,
                      ),

                      _buildProgressItem(
                        'Monitoring',
                        monitoring,
                        totalKlasifikasi,
                        Colors.orange,
                      ),

                      _buildProgressItem(
                        'Pelatihan',
                        pelatihan,
                        totalKlasifikasi,
                        Colors.green,
                      ),

                      const SizedBox(height: 20),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _buildBadge("Teladan", platinum.toString()),
                          _buildBadge("Berprestasi", gold.toString()),
                          _buildBadge("Aktif", silver.toString()),
                          _buildBadge("Perlu Pembinaan", pembinaan.toString()),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Laporan Anomali',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                laporanAnomali.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Center(
                          child: Text('Tidak ada laporan anomali'),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: laporanAnomali.length,
                        itemBuilder: (context, index) {
                          final item = laporanAnomali[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.red.shade100),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        Icons.warning_amber_rounded,
                                        color: Colors.red,
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Text(
                                        item['namaUser'] ?? '-',
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                Text(
                                  item['kegiatan'] ?? '-',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.4,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    item['kategori'] ?? 'Tidak Diketahui',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 16),

                                Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          _latihDataAnomali(
                                            item['docId'],
                                            item['kegiatan'],
                                          );
                                        },
                                        icon: const Icon(Icons.school),
                                        label: const Text('Latih Data'),
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          _hapusLaporanAnomali(item['docId']);
                                        },
                                        icon: const Icon(Icons.delete_outline),
                                        label: const Text('Hapus Laporan'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                const SizedBox(height: 28),

                const Text(
                  'Riwayat Klasifikasi',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                allKegiatan.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Center(
                          child: Text('Belum ada data klasifikasi'),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: allKegiatan.length,

                        itemBuilder: (context, index) {
                          final item = allKegiatan[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),

                            padding: const EdgeInsets.all(18),

                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  item['namaUser'] ?? '-',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(item['kegiatan'] ?? '-'),

                                const SizedBox(height: 12),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),

                                  decoration: BoxDecoration(
                                    color: _getCategoryColor(
                                      item['kategori'],
                                    ).withValues(alpha: 0.15),

                                    borderRadius: BorderRadius.circular(14),
                                  ),

                                  child: Text(
                                    item['kategori'] ?? '-',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _getCategoryColor(
                                        item['kategori'],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(String title, String total, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,

        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(icon, size: 38, color: Colors.black87),
          ),

          const SizedBox(height: 18),

          Text(
            total,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Color(0xff1F1F29),
            ),
          ),

          const SizedBox(height: 6),

          Flexible(
            child: Text(
              title,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String title, String total) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: Colors.grey.shade300),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,

            decoration: BoxDecoration(
              color: _getBadgeColor(title),
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 8),

          Text(
            '$title : $total',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String kategori) {
    switch (kategori) {
      case 'Operasional':
        return Colors.blue;

      case 'Administratif':
        return Colors.purple;

      case 'Monitoring':
        return Colors.orange;

      case 'Pelatihan':
        return Colors.green;

      default:
        return Colors.grey;
    }
  }

  Color _getBadgeColor(String badge) {
    switch (badge) {
      case 'Teladan':
        return Colors.green;

      case 'Berprestasi':
        return Colors.blue;

      case 'Aktif':
        return Colors.orange;

      case 'Perlu Pembinaan':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  Widget _buildProgressItem(String title, int value, int total, Color color) {
    final percent = total == 0 ? 0.0 : value / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),

              Text(
                '${(percent * 100).toStringAsFixed(0)}%',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 8),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),

            child: LinearProgressIndicator(
              minHeight: 10,
              value: percent,
              color: color,
              backgroundColor: Colors.grey.shade200,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,

          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 8),

        Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildFilter(String title) {
    final isSelected = selectedFilter == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = title;
        });
      },

      child: Container(
        margin: const EdgeInsets.only(right: 10),

        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),

        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,

          borderRadius: BorderRadius.circular(16),
        ),

        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
