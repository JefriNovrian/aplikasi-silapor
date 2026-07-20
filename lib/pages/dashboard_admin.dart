import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_page.dart';
import 'laporan_admin_page.dart';

class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({super.key});

  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  int selectedIndex = 0;

  String selectedFilter = 'all';
  TextEditingController searchController = TextEditingController();

  void _showDetailLaporan(
    BuildContext context,
    String docId,
    Map<String, dynamic> data,
  ) {
    final kegiatan = List<Map<String, dynamic>>.from(data['kegiatan'] ?? []);
    final fotoKegiatan = List<String>.from(data['fotoKegiatan'] ?? []);

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
            ),

            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Laporan',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Text(
                          'Pelaksana: ${data['namaUser'] ?? '-'}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 18),

                        ...kegiatan.map((item) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 18),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Bentuk: ${item['bentuk'] ?? '-'}'),

                                const SizedBox(height: 8),

                                Text(
                                  'Waktu: '
                                  '${item['jamMulai']}'
                                  ' - '
                                  '${item['jamSelesai']}',
                                ),

                                const SizedBox(height: 8),

                                Text('Lokasi: ${item['lokasi']}'),

                                const SizedBox(height: 8),

                                Text('Hasil: ${item['hasil']}'),

                                const SizedBox(height: 15),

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
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                        child: const Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.photo_library_outlined,
                                              size: 50,
                                              color: Colors.grey,
                                            ),
                                            SizedBox(height: 8),
                                            Text('Tidak ada dokumentasi'),
                                          ],
                                        ),
                                      )
                                    : SizedBox(
                                        height: 120,
                                        child: ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: fotoKegiatan.length,
                                          itemBuilder: (context, fotoIndex) {
                                            return Container(
                                              width: 180,
                                              margin: const EdgeInsets.only(
                                                right: 10,
                                              ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                                child: Image.network(
                                                  fotoKegiatan[fotoIndex],
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                if ((data['status'] ?? '').toString().trim().toLowerCase() ==
                    'pending_admin')
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('laporan')
                                .doc(docId)
                                .update({
                                  'status': 'pending_atasan',

                                  'approvedAdminAt':
                                      FieldValue.serverTimestamp(),
                                });

                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          child: const Text('Approve'),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final catatanController = TextEditingController();

                            showDialog(
                              context: context,
                              builder: (_) {
                                return AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),

                                  title: const Text('Catatan Revisi Admin'),

                                  content: TextField(
                                    controller: catatanController,
                                    maxLines: 4,
                                    decoration: InputDecoration(
                                      hintText: 'Masukkan catatan revisi...',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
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
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.orange,
                                      ),

                                      onPressed: () async {
                                        final catatan = catatanController.text
                                            .trim();

                                        if (catatan.isEmpty) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Catatan revisi wajib diisi',
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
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

                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                      },

                                      child: const Text('Simpan'),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                          child: const Text('Revision'),
                        ),
                      ),
                    ],
                  ),

                if ([
                  'pending_admin',
                  'revision_admin',
                  'revision_atasan',
                ].contains(
                  (data['status'] ?? '').toString().trim().toLowerCase(),
                ))
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);

                        _showEditLaporan(context, docId, data);
                      },
                      child: const Text('Edit'),
                    ),
                  ),

                if ((data['status'] ?? '').toString().trim().toLowerCase() ==
                    'validated')
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text(
                        'Sudah divalidasi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditLaporan(
    BuildContext context,
    String docId,
    Map<String, dynamic> data,
  ) {
    final kegiatan = List<Map<String, dynamic>>.from(data['kegiatan'] ?? []);

    if (kegiatan.isEmpty) return;

    final bentukController = TextEditingController(
      text: kegiatan[0]['bentuk'] ?? '',
    );

    final hasilController = TextEditingController(
      text: kegiatan[0]['hasil'] ?? '',
    );

    final lokasiController = TextEditingController(
      text: kegiatan[0]['lokasi'] ?? '',
    );

    final jamMulaiController = TextEditingController(
      text: kegiatan[0]['jamMulai'] ?? '',
    );

    final jamSelesaiController = TextEditingController(
      text: kegiatan[0]['jamSelesai'] ?? '',
    );

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Edit Laporan',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: bentukController,
                    decoration: const InputDecoration(
                      labelText: 'Bentuk Kegiatan',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: hasilController,
                    decoration: const InputDecoration(
                      labelText: 'Hasil Kegiatan',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: lokasiController,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: jamMulaiController,
                    readOnly: true,
                    enableInteractiveSelection: false,
                    decoration: InputDecoration(
                      labelText: 'Jam Mulai',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.lock),
                      filled: true,
                      fillColor: Colors.grey.shade200,
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: jamSelesaiController,
                    readOnly: true,
                    enableInteractiveSelection: false,
                    decoration: InputDecoration(
                      labelText: 'Jam Selesai',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.lock),
                      filled: true,
                      fillColor: Colors.grey.shade200,
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF4BF18),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () async {
                        kegiatan[0] = {
                          ...kegiatan[0],
                          'bentuk': bentukController.text,
                          'hasil': hasilController.text,
                          'lokasi': lokasiController.text,
                        };

                        await FirebaseFirestore.instance
                            .collection('laporan')
                            .doc(docId)
                            .update({
                              'kegiatan': kegiatan,

                              'editedByAdmin': true,

                              /// reset workflow
                              'status': data['status'] == 'revision_atasan'
                                  ? 'pending_atasan'
                                  : 'pending_admin',

                              /// reset catatan
                              'catatanAdmin': '',
                              'catatanAtasan': '',

                              'updatedAt': FieldValue.serverTimestamp(),
                            });

                        Navigator.pop(context);
                      },
                      child: const Text('Simpan Perubahan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showTambahUserDialog() {
    final namaController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    String selectedRole = 'anggota';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tambah User',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Tambah akun baru berdasarkan role',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),

                      const SizedBox(height: 24),

                      TextField(
                        controller: namaController,
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: selectedRole,
                        decoration: InputDecoration(
                          labelText: 'Role',
                          prefixIcon: const Icon(Icons.badge),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'admin',
                            child: Text('Admin'),
                          ),
                          DropdownMenuItem(
                            value: 'atasan',
                            child: Text('Atasan'),
                          ),
                          DropdownMenuItem(
                            value: 'anggota',
                            child: Text('Anggota'),
                          ),
                        ],
                        onChanged: (value) {
                          setModalState(() {
                            selectedRole = value!;
                          });
                        },
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF4BF18),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: () async {
                            try {
                              final adminEmail =
                                  FirebaseAuth.instance.currentUser?.email;

                              final adminPasswordController =
                                  TextEditingController();

                              /// dialog password admin
                              final adminPassword = await showDialog<String>(
                                context: context,
                                builder: (_) {
                                  return AlertDialog(
                                    title: const Text('Verifikasi Admin'),
                                    content: TextField(
                                      controller: adminPasswordController,
                                      obscureText: true,
                                      decoration: const InputDecoration(
                                        hintText: 'Masukkan password admin',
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
                                        onPressed: () {
                                          Navigator.pop(
                                            context,
                                            adminPasswordController.text.trim(),
                                          );
                                        },
                                        child: const Text('Lanjut'),
                                      ),
                                    ],
                                  );
                                },
                              );

                              if (adminPassword == null ||
                                  adminPassword.isEmpty) {
                                return;
                              }

                              /// buat user baru
                              final credential = await FirebaseAuth.instance
                                  .createUserWithEmailAndPassword(
                                    email: emailController.text.trim(),
                                    password: passwordController.text.trim(),
                                  );

                              /// simpan firestore
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(credential.user!.uid)
                                  .set({
                                    'nama': namaController.text.trim(),
                                    'email': emailController.text.trim(),
                                    'role': selectedRole,
                                    'isDeleted': false,
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });

                              /// login balik ke admin
                              await FirebaseAuth.instance
                                  .signInWithEmailAndPassword(
                                    email: adminEmail!,
                                    password: adminPassword,
                                  );

                              /// clear field
                              namaController.clear();
                              emailController.clear();
                              passwordController.clear();

                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: Colors.green,
                                    content: Text('User berhasil ditambahkan'),
                                  ),
                                );
                              }
                            } on FirebaseAuthException catch (e) {
                              String message = 'Terjadi kesalahan';

                              if (e.code == 'email-already-in-use') {
                                message = 'Email sudah digunakan';
                              } else if (e.code == 'weak-password') {
                                message = 'Password terlalu lemah';
                              } else if (e.code == 'invalid-email') {
                                message = 'Format email tidak valid';
                              }

                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text(message)));
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          },
                          child: const Text('Tambah User'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showKelolaUserDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kelola User',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(
                  'Daftar seluruh pengguna aplikasi',
                  style: TextStyle(color: Colors.grey.shade600),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final users = snapshot.data!.docs;

                      return ListView.builder(
                        itemCount: users.length,
                        itemBuilder: (context, index) {
                          final doc = users[index];

                          final data = doc.data() as Map<String, dynamic>;

                          final isCurrentUser =
                              doc.id == FirebaseAuth.instance.currentUser?.uid;

                          Color roleColor;

                          switch (data['role']) {
                            case 'admin':
                              roleColor = Colors.red;
                              break;

                            case 'atasan':
                              roleColor = Colors.blue;
                              break;

                            default:
                              roleColor = Colors.green;
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),

                              leading: CircleAvatar(
                                radius: 28,
                                backgroundColor: roleColor.withValues(
                                  alpha: 0.15,
                                ),
                                child: Text(
                                  (data['nama'] ?? 'A')
                                      .toString()
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: TextStyle(
                                    color: roleColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              title: Text(
                                data['nama'] ?? '-',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),

                                  Text(data['email'] ?? '-'),

                                  const SizedBox(height: 8),

                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: roleColor.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Text(
                                          (data['role'] ?? '-')
                                              .toString()
                                              .toUpperCase(),
                                          style: TextStyle(
                                            color: roleColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (data['isDeleted'] ?? false)
                                              ? Colors.red.withValues(
                                                  alpha: 0.12,
                                                )
                                              : Colors.green.withValues(
                                                  alpha: 0.12,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Text(
                                          (data['isDeleted'] ?? false)
                                              ? 'NONAKTIF'
                                              : 'AKTIF',
                                          style: TextStyle(
                                            color: (data['isDeleted'] ?? false)
                                                ? Colors.red
                                                : Colors.green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              trailing: isCurrentUser
                                  ? const Icon(Icons.lock, color: Colors.grey)
                                  : IconButton(
                                      icon: Icon(
                                        (data['isDeleted'] ?? false)
                                            ? Icons.restore
                                            : Icons.delete,
                                        color: (data['isDeleted'] ?? false)
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                      onPressed: () async {
                                        final isDeleted =
                                            data['isDeleted'] ?? false;

                                        await FirebaseFirestore.instance
                                            .collection('users')
                                            .doc(doc.id)
                                            .update({'isDeleted': !isDeleted});

                                        if (!mounted) return;

                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              isDeleted
                                                  ? 'User berhasil diaktifkan'
                                                  : 'User dinonaktifkan',
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  //warna background
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: const Color(0xFFFFFCF8),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      backgroundColor: const Color(0xFFFFFCF8),

      body: SafeArea(
        child: selectedIndex == 0
            ? StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('laporan')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  final latestDocs = docs.take(5).toList();

                  final totalLaporan = docs.length;

                  final totalPending = docs.where((e) {
                    final data = e.data() as Map<String, dynamic>;
                    return data['status'] == 'pending_admin';
                  }).length;

                  final totalRevision = docs.where((e) {
                    final data = e.data() as Map<String, dynamic>;

                    final status = data['status'];

                    return status == 'revision_admin' ||
                        status == 'revision_atasan';
                  }).length;

                  final totalValidated = docs.where((e) {
                    final data = e.data() as Map<String, dynamic>;
                    return data['status'] == 'validated';
                  }).length;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// HEADER
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFDF9),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: const Color(0xFFF0E5CF)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF2CC),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.waving_hand_rounded,
                                      color: Color(0xFFE4B52C),
                                      size: 18,
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  Text(
                                    'Selamat datang kembali,',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              StreamBuilder<DocumentSnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(
                                      FirebaseAuth.instance.currentUser?.uid ??
                                          '',
                                    )
                                    .snapshots(),
                                builder: (context, userSnapshot) {
                                  if (!userSnapshot.hasData) {
                                    return const SizedBox();
                                  }

                                  final userData =
                                      userSnapshot.data!.data()
                                          as Map<String, dynamic>?;

                                  return Text(
                                    userData?['nama'] ?? 'Admin',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E1E2D),
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 4),

                              Text(
                                'Kelola laporan anggota secara realtime',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),

                              const SizedBox(height: 12),

                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                                  style: const TextStyle(
                                    color: Color(0xFFB7A98A),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        /// STATISTIK
                        const Text(
                          'Ringkasan',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E1E2D),
                          ),
                        ),

                        const SizedBox(height: 12),

                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.08,
                          children: [
                            _buildStatCard(
                              title: 'Total',
                              value: totalLaporan.toString(),
                              icon: Icons.list_alt,
                              color: Colors.black,
                            ),

                            _buildStatCard(
                              title: 'Pending',
                              value: totalPending.toString(),
                              icon: Icons.access_time,
                              color: Colors.orange,
                            ),

                            _buildStatCard(
                              title: 'Revision',
                              value: totalRevision.toString(),
                              icon: Icons.edit_note,
                              color: Colors.red,
                            ),

                            _buildStatCard(
                              title: 'Validated',
                              value: totalValidated.toString(),
                              icon: Icons.check_circle,
                              color: Colors.green,
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        /// LAPORAN TERBARU
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Laporan Terbaru',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E1E2D),
                              ),
                            ),

                            TextButton(
                              onPressed: () {
                                setState(() {
                                  selectedIndex = 1;
                                });
                              },
                              child: const Text(
                                'Lihat Semua',
                                style: TextStyle(
                                  color: Color(0xFFE4B52C),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: latestDocs.length,
                          itemBuilder: (context, index) {
                            final doc = latestDocs[index];

                            final data = doc.data() as Map<String, dynamic>;

                            final kegiatan = List<Map<String, dynamic>>.from(
                              data['kegiatan'] ?? [],
                            );

                            Color badgeColor;
                            Color textColor;
                            String statusText;

                            switch (data['status']) {
                              case 'pending_admin':
                                badgeColor = Colors.orange.shade100;
                                textColor = Colors.orange;
                                statusText = 'Pending Admin';
                                break;

                              case 'pending_atasan':
                                badgeColor = Colors.blue.shade100;
                                textColor = Colors.blue;
                                statusText = 'Ke Atasan';
                                break;

                              case 'revision_admin':
                                badgeColor = Colors.red.shade100;
                                textColor = Colors.red;
                                statusText = 'Revisi Admin';
                                break;

                              case 'revision_atasan':
                                badgeColor = Colors.deepOrange.shade100;
                                textColor = Colors.deepOrange;
                                statusText = 'Revisi Atasan';
                                break;

                              case 'validated':
                                badgeColor = Colors.green.shade100;
                                textColor = Colors.green;
                                statusText = 'Validated';
                                break;

                              default:
                                badgeColor = Colors.grey.shade200;
                                textColor = Colors.black54;
                                statusText = 'Unknown';
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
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
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    kegiatan.isNotEmpty
                                        ? kegiatan[0]['bentuk'] ?? '-'
                                        : '-',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Color(0xFF7B7B7B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: badgeColor,
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Text(
                                          statusText,
                                          style: TextStyle(
                                            color: textColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),

                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFFFF7E8,
                                          ),
                                          foregroundColor: const Color(
                                            0xFFB88900,
                                          ),
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                        ),
                                        onPressed: () {
                                          _showDetailLaporan(
                                            context,
                                            doc.id,
                                            data,
                                          );
                                        },
                                        child: const Text('Lihat'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              )
            : selectedIndex == 1
            ? const LaporanAdminPage()
            : StreamBuilder<DocumentSnapshot>(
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
                    return const Center(
                      child: Text('Data admin tidak ditemukan'),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Profile Admin',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 24),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),

                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 45,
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

                              const SizedBox(height: 16),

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
                                  color: const Color(
                                    0xFFF4BF18,
                                  ).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  (data['role'] ?? '-')
                                      .toString()
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFF4BF18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        const Text(
                          'Pengaturan',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _profileMenu(
                          icon: Icons.person_add_alt_1,
                          title: 'Tambah User',
                          subtitle: 'Tambah admin, atasan, anggota',
                          onTap: () {
                            _showTambahUserDialog();
                          },
                        ),

                        _profileMenu(
                          icon: Icons.groups,
                          title: 'Kelola User',
                          subtitle: 'Lihat semua pengguna',
                          onTap: () {
                            _showKelolaUserDialog();
                          },
                        ),

                        _profileMenu(
                          icon: Icons.logout,
                          title: 'Logout',
                          subtitle: 'Keluar dari akun admin',
                          onTap: () async {
                            await FirebaseAuth.instance.signOut();

                            if (mounted) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const HomePage(),
                                ),
                                (route) => false,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),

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
            _navItem(Icons.assignment, 'Laporan', 1),
            _navItem(Icons.person, 'Profile', 2),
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
            color: isSelected ? const Color(0xFFF4BF18) : Colors.white70,
          ),

          const SizedBox(height: 5),

          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFFF4BF18) : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0E7D6)),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E1E2D),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF7A7A7A),
            ),
          ),

          const SizedBox(height: 12),

          Center(
            child: Container(
              width: 38,
              height: 3,
              decoration: BoxDecoration(
                color: const Color(0xFFE4B52C),
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileMenu({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),

      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEAE6DB))),
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),

        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFF4BF18).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: const Color(0xFFF4BF18)),
        ),

        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),

        subtitle: Text(subtitle),

        trailing: const Icon(Icons.arrow_forward_ios, size: 18),

        onTap: onTap,
      ),
    );
  }
}
