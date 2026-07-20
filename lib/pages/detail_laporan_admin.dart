import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'input_kegiatan_page.dart';

class DetailLaporanAdmin extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;

  const DetailLaporanAdmin({
    super.key,
    required this.docId,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final kegiatan = List<Map<String, dynamic>>.from(data['kegiatan'] ?? []);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF7),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFCF7),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: const Text(
          'Detail Laporan',
          style: TextStyle(
            color: Color(0xFF1E1E2D),
            fontWeight: FontWeight.w700,
          ),
        ),

        iconTheme: const IconThemeData(color: Color(0xFF1E1E2D)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 120),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFF1E6D3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    data['namaUser'] ?? '-',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 6),

                  _buildStatusBadge(data['status']?.toString() ?? ''),
                ],
              ),
            ),

            const SizedBox(height: 18),

            ...kegiatan.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 16),

                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),

                  border: Border.all(color: const Color(0xFFF1E7D5)),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.025),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      item['bentuk'] ?? '-',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E1E2D),
                      ),
                    ),

                    const SizedBox(height: 10),

                    _buildInfoRow(
                      Icons.location_on_outlined,
                      'Lokasi',
                      item['lokasi'] ?? '-',
                    ),

                    const SizedBox(height: 12),

                    _buildInfoRow(
                      Icons.assignment_outlined,
                      'Hasil',
                      item['hasil'] ?? '-',
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Dokumentasi',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 10),

                    if ((data['fotoKegiatan'] ?? []).isNotEmpty)
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: (data['fotoKegiatan'] as List).length,
                          itemBuilder: (context, index) {
                            final foto = (data['fotoKegiatan'] as List)[index];

                            return Container(
                              margin: const EdgeInsets.only(right: 10),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  foto,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(20),
                        child: const Text('Tidak ada dokumentasi'),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),

          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: const Color(0xFFF1E7D5))),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final catatanController = TextEditingController();

                        showDialog(
                          context: context,
                          builder: (_) {
                            return AlertDialog(
                              title: const Text('Catatan Revisi'),

                              content: TextField(
                                controller: catatanController,
                                maxLines: 4,

                                decoration: const InputDecoration(
                                  hintText: 'Masukkan catatan revisi...',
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
                                  onPressed: () async {
                                    final catatan = catatanController.text
                                        .trim();

                                    if (catatan.isEmpty) {
                                      return;
                                    }

                                    await FirebaseFirestore.instance
                                        .collection('laporan')
                                        .doc(docId)
                                        .update({
                                          'status': 'revision_admin',

                                          'catatanAdmin': catatan,

                                          'updatedAt':
                                              FieldValue.serverTimestamp(),
                                        });

                                    if (context.mounted) {
                                      Navigator.pop(context);

                                      Navigator.pop(context);
                                    }
                                  },

                                  child: const Text('Simpan'),
                                ),
                              ],
                            );
                          },
                        );
                      },

                      child: const Text(
                        'Revision',
                        style: TextStyle(
                          color: Color(0xFFD64545),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('laporan')
                            .doc(docId)
                            .update({
                              'status': 'pending_atasan',

                              'approvedAdminAt': FieldValue.serverTimestamp(),
                            });

                        if (context.mounted) {
                          Navigator.pop(context);
                        }
                      },

                      child: const Text(
                        'Approve',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,

                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => InputKegiatanPage(
                          laporanId: docId,
                          laporanData: data,
                          isAdminEdit: true,
                        ),
                      ),
                    );
                  },

                  child: const Text('Edit Laporan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4D9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFFE4B52C), size: 20),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Color(0xFF9A9A9A)),
              ),

              const SizedBox(height: 2),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E2D),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case 'pending_admin':
        bgColor = const Color(0xFFFFF3D8);
        textColor = const Color(0xFFD89B00);
        label = 'Pending Admin';
        break;

      case 'revision_admin':
        bgColor = const Color(0xFFFFE4E4);
        textColor = const Color(0xFFD64545);
        label = 'Revisi';
        break;

      case 'validated':
        bgColor = const Color(0xFFE7F8EC);
        textColor = const Color(0xFF1F9D55);
        label = 'Validated';
        break;

      default:
        bgColor = const Color(0xFFE9EEF8);
        textColor = const Color(0xFF3B82F6);
        label = 'Ke Atasan';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
      ),

      child: Text(
        label,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w700),
      ),
    );
  }
}
