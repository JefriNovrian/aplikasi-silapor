import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'detail_laporan_admin.dart';

class LaporanAdminPage extends StatefulWidget {
  const LaporanAdminPage({super.key});

  @override
  State<LaporanAdminPage> createState() => _LaporanAdminPageState();
}

class _LaporanAdminPageState extends State<LaporanAdminPage> {
  String selectedFilter = 'all';

  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('laporan')
          .orderBy('createdAt', descending: true)
          .snapshots(),

      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        final filteredDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;

          final status = (data['status'] ?? '').toString().toLowerCase();

          final nama = (data['namaUser'] ?? '').toString().toLowerCase();

          final search = searchController.text.toLowerCase();

          final matchSearch = nama.contains(search);

          final matchFilter = selectedFilter == 'all'
              ? true
              : status == selectedFilter;

          return matchSearch && matchFilter;
        }).toList();

        return Container(
          color: const Color(0xFFFFFCF7),

          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 110),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFF2E7D3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4D9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          color: Color(0xFFE4B52C),
                          size: 26,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Laporan Anggota',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E1E2D),
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              'Kelola & validasi laporan',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFF1E6D2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: TextField(
                    controller: searchController,

                    onChanged: (_) {
                      setState(() {});
                    },

                    style: const TextStyle(fontSize: 15),

                    decoration: InputDecoration(
                      hintText: 'Cari nama anggota...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),

                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFFE4B52C),
                      ),

                      border: InputBorder.none,

                      contentPadding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: Row(
                    children: [
                      _filterChip('Semua', 'all'),

                      _filterChip('Pending', 'pending_admin'),

                      _filterChip('Revisi', 'revision_admin'),

                      _filterChip('Validasi', 'validated'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: filteredDocs.isEmpty ? 1 : filteredDocs.length,

                  itemBuilder: (context, index) {
                    if (filteredDocs.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 70),

                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 58,
                              color: Colors.grey.shade400,
                            ),

                            const SizedBox(height: 16),

                            const Text(
                              'Tidak ada laporan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E1E2D),
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              'Coba ubah filter atau pencarian',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      );
                    }

                    final doc = filteredDocs[index];

                    final data = doc.data() as Map<String, dynamic>;

                    final kegiatan = List<Map<String, dynamic>>.from(
                      data['kegiatan'] ?? [],
                    );

                    return InkWell(
                      borderRadius: BorderRadius.circular(18),

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DetailLaporanAdmin(docId: doc.id, data: data),
                          ),
                        );
                      },

                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),

                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0xFFF4EEE3),
                              width: 0.8,
                            ),
                          ),
                        ),

                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3D9),
                                borderRadius: BorderRadius.circular(18),
                              ),

                              child: Center(
                                child: Text(
                                  (data['namaUser'] ?? 'A')
                                      .toString()
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    color: Color(0xFFE4B52C),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data['namaUser'] ?? '-',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1E1E2D),
                                        ),
                                      ),

                                      const SizedBox(height: 3),

                                      Text(
                                        _formatDate(data['createdAt']),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF9B9B9B),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    kegiatan.isNotEmpty
                                        ? kegiatan[0]['bentuk'] ?? '-'
                                        : '-',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF6B6B6B),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  _buildStatusBadge(
                                    data['status']?.toString() ?? '',
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 18,
                              color: Color(0xFFBDBDBD),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) {
      return '-';
    }

    final date = (timestamp as Timestamp).toDate();

    const months = [
      '',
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

    return '${date.day} ${months[date.month]} ${date.year}';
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),

      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
      ),

      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _filterChip(String title, String value) {
    final isSelected = selectedFilter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 10),

      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = value;
          });
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),

          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),

          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF7E7) : Colors.white,

            borderRadius: BorderRadius.circular(18),

            border: Border.all(
              width: 1,
              color: isSelected
                  ? const Color(0xFFE7C35A)
                  : const Color(0xFFF2ECE1),
            ),
          ),

          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
              color: isSelected
                  ? const Color(0xFFE4B52C)
                  : const Color(0xFF777777),
            ),
          ),
        ),
      ),
    );
  }
}
