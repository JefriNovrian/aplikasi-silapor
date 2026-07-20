import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/naive_bayes_service.dart';

class LaporanAtasanPage extends StatelessWidget {
  const LaporanAtasanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F5F7),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Laporan Anggota',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
            fontSize: 24,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('laporan')
            .where(
              'status',
              whereIn: ['pending_atasan', 'revision_atasan', 'validated'],
            )
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada laporan'));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),

            itemCount: docs.length,

            itemBuilder: (context, index) {
              final laporan = docs[index].data() as Map<String, dynamic>;

              final docId = docs[index].id;

              final kegiatanList =
                  (laporan['kegiatan'] as List<dynamic>?)
                      ?.cast<Map<String, dynamic>>() ??
                  [];

              final status = laporan['status'] ?? 'pending';

              return Container(
                margin: const EdgeInsets.only(bottom: 18),

                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    /// HEADER
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFFFFF3D4),

                          child: const Icon(
                            Icons.person,
                            size: 32,
                            color: Color(0xFFF4BF18),
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                laporan['namaUser'] ?? '-',

                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E1E2D),
                                ),
                              ),

                              const SizedBox(height: 2),

                              Text(
                                kegiatanList.isNotEmpty
                                    ? kegiatanList.first['bentuk'] ?? '-'
                                    : '-',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    ...kegiatanList.map((kegiatan) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 18),
                        padding: const EdgeInsets.all(14),

                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F8F8),
                          borderRadius: BorderRadius.circular(18),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              kegiatan['bentuk'] ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              kegiatan['hasil'] ?? '-',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF424242),
                                height: 1.4,
                              ),
                            ),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),

                                const SizedBox(width: 8),

                                Text(
                                  '${kegiatan['jamMulai'] ?? '-'} - ${kegiatan['jamSelesai'] ?? '-'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: Text(kegiatan['lokasi'] ?? '-'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),

                    /// STATUS
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),

                      decoration: BoxDecoration(
                        color: status == 'approved'
                            ? const Color(0xFFE8F5E9)
                            : status == 'revision'
                            ? const Color(0xFFFFEBEE)
                            : const Color(0xFFFFF4DD),

                        borderRadius: BorderRadius.circular(50),
                      ),

                      child: Text(
                        status[0].toUpperCase() + status.substring(1),

                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,

                          color: status == 'approved'
                              ? Colors.green
                              : status == 'revision'
                              ? Colors.red
                              : const Color(0xFFFF9800),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    /// BUTTON
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 42,

                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final kegiatanList =
                                    (laporan['kegiatan'] as List?)
                                        ?.cast<Map<String, dynamic>>() ??
                                    [];

                                final hasilKlasifikasi =
                                    await NaiveBayesService.classifyLaporan(
                                      kegiatanList,
                                    );

                                await FirebaseFirestore.instance
                                    .collection('laporan')
                                    .doc(docId)
                                    .update({
                                      'status': 'validated',

                                      'validatedAt': Timestamp.now(),

                                      'hasilKlasifikasi': hasilKlasifikasi,
                                    });

                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Laporan berhasil divalidasi',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(
                                Icons.check,
                                size: 18,
                                color: Colors.white,
                              ),

                              label: const Text(
                                'Approve',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),

                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: const Color(0xFF43A047),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: SizedBox(
                            height: 46,

                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('laporan')
                                    .doc(docId)
                                    .update({
                                      'status': 'revision_atasan',
                                      'revisionAt': Timestamp.now(),
                                    });

                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Laporan dikembalikan untuk revisi',
                                      ),
                                    ),
                                  );
                                }
                              },

                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: Colors.white,
                              ),

                              label: const Text(
                                'Revision',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),

                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: const Color(0xFFE53935),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
