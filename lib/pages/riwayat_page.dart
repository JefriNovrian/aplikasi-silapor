import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:aplikasi_silapor/pages/input_kegiatan_page.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  String selectedFilter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F5F7),
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: const Text(
          'Riwayat Laporan',
          style: TextStyle(
            color: Color(0xFF1E1E2D),
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: -0.3,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1E1E2D)),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('laporan')
            .where('email', isEqualTo: user?.email)
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          final filteredDocs = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] ?? '';

            if (selectedFilter == 'Semua') {
              return true;
            }

            if (selectedFilter == 'Pending') {
              return status == 'pending_admin' || status == 'pending_atasan';
            }

            if (selectedFilter == 'Revisi') {
              return status == 'revision_admin' || status == 'revision_atasan';
            }

            if (selectedFilter == 'Validasi') {
              return status == 'validated';
            }

            return true;
          }).toList();

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada riwayat laporan',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return Column(
            children: [
              SizedBox(
                height: 64,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  children: [
                    _buildFilterChip('Semua'),
                    _buildFilterChip('Pending'),
                    _buildFilterChip('Revisi'),
                    _buildFilterChip('Validasi'),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                  itemCount: filteredDocs.length,

                  itemBuilder: (context, index) {
                    final data =
                        filteredDocs[index].data() as Map<String, dynamic>;

                    final kegiatan = (data['kegiatan'] as List?) ?? [];

                    final kegiatanPertama = kegiatan.isNotEmpty
                        ? kegiatan.first
                        : {};

                    final status = data['status'] ?? 'pending';
                    final catatanAdmin = data['catatanAdmin'] ?? '';

                    final catatanAtasan = data['catatanAtasan'] ?? '';

                    Color statusColor;
                    Color statusBg;
                    IconData statusIcon;

                    String statusText;

                    switch (status) {
                      case 'validated':
                        statusText = 'Tervalidasi';
                        break;

                      case 'revision_admin':
                        statusText = 'Revisi Admin';
                        break;

                      case 'revision_atasan':
                        statusText = 'Revisi Atasan';
                        break;

                      case 'pending_admin':
                        statusText = 'Menunggu Admin';
                        break;

                      case 'pending_atasan':
                        statusText = 'Menunggu Atasan';
                        break;

                      default:
                        statusText = 'Diproses';
                    }

                    if (status == 'validated') {
                      statusColor = Colors.green;
                      statusBg = const Color(0xFFE8F5E9);
                      statusIcon = Icons.check_circle;
                    } else if (status == 'revision_admin' ||
                        status == 'revision_atasan') {
                      statusColor = Colors.red;
                      statusBg = const Color(0xFFFFEBEE);
                      statusIcon = Icons.edit_note;
                    } else {
                      statusColor = Colors.orange;
                      statusBg = const Color(0xFFFFF4DD);
                      statusIcon = Icons.access_time;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),

                      padding: const EdgeInsets.all(20),

                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFDF9),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: const Color(0xFFF0E7D6),
                          width: 1,
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          /// HEADER
                          Row(
                            children: [
                              Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFFFF4DA),
                                  border: Border.all(
                                    color: const Color(0xFFF3E4BE),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.person_rounded,
                                  size: 34,
                                  color: Color(0xFFE4B52C),
                                ),
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      data['namaUser'] ?? '-',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1F2232),
                                        letterSpacing: -0.3,
                                      ),
                                    ),

                                    const SizedBox(height: 3),

                                    Text(
                                      kegiatanPertama['bentuk'] ?? '-',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          /// HASIL
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hasil Kegiatan',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                  color: Color(0xFFB2A58A),
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                kegiatanPertama['hasil']?.toString() ?? '-',
                                style: const TextStyle(
                                  fontSize: 17,
                                  height: 1.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF3B3B3B),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          /// JAM
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F6F2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${kegiatanPertama['jamMulai'] ?? '-'} - ${kegiatanPertama['jamSelesai'] ?? '-'}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Color(0xFF2D2D2D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),

                          /// LOKASI
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9F7F2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    kegiatanPertama['lokasi']?.toString() ??
                                        '-',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF2D2D2D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          /// STATUS
                          /// STATUS + AKSI
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    constraints: const BoxConstraints(
                                      minHeight: 42,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(100),
                                      border: Border.all(
                                        color: statusColor.withOpacity(0.12),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          statusIcon,
                                          size: 16,
                                          color: statusColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            statusText,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: statusColor,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const Spacer(),

                                  /// BUTTON EDIT
                                  if (status == 'revision_admin' ||
                                      status == 'revision_atasan')
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => InputKegiatanPage(
                                              laporanId: filteredDocs[index].id,
                                              laporanData: data,
                                            ),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: const Color(
                                          0xFFE4B52C,
                                        ),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(Icons.edit, size: 18),
                                      label: const Text(
                                        'Perbaiki',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              /// CATATAN ADMIN
                              if (catatanAdmin.toString().trim().isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 14),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFFAEF),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFF2E4BC),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF2CC),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.admin_panel_settings_rounded,
                                          color: Color(0xFFE4B52C),
                                          size: 20,
                                        ),
                                      ),

                                      const SizedBox(width: 12),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Catatan Admin',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF1F2232),
                                              ),
                                            ),

                                            const SizedBox(height: 6),

                                            Text(
                                              catatanAdmin,
                                              style: const TextStyle(
                                                height: 1.5,
                                                fontSize: 14,
                                                color: Color(0xFF555555),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              /// CATATAN ATASAN
                              if (catatanAtasan.toString().trim().isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 14),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFDCE6F2),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAF2FF),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.workspace_premium_rounded,
                                          color: Color(0xFF5C7AEA),
                                          size: 20,
                                        ),
                                      ),

                                      const SizedBox(width: 12),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Catatan Atasan',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF1F2232),
                                              ),
                                            ),

                                            const SizedBox(height: 6),

                                            Text(
                                              catatanAtasan,
                                              style: const TextStyle(
                                                height: 1.5,
                                                fontSize: 14,
                                                color: Color(0xFF555555),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = selectedFilter == label;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFE4B52C)
                : const Color(0xFFFFF8EA),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFE4B52C)
                  : const Color(0xFFEADDBA),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF8A7B58),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
