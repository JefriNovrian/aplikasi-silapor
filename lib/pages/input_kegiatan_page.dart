import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/cloudinary_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';

class InputKegiatanPage extends StatefulWidget {
  final String? laporanId;
  final Map<String, dynamic>? laporanData;

  final bool isAdminEdit;

  const InputKegiatanPage({
    super.key,
    this.laporanId,
    this.laporanData,

    this.isAdminEdit = false,
  });

  @override
  State<InputKegiatanPage> createState() => _InputKegiatanPageState();
}

class KegiatanData {
  TextEditingController lokasiController = TextEditingController();

  TextEditingController bentukController = TextEditingController();

  TextEditingController hasilController = TextEditingController();

  String jamMulai = '00:00';
  String jamSelesai = '00:00';
}

class _InputKegiatanPageState extends State<InputKegiatanPage> {
  int currentStep = 0;
  bool isLoading = false;

  bool get isEditMode => widget.laporanId != null;

  String namaUser = 'Loading...';

  final TextEditingController anggotaController = TextEditingController();

  List<String> anggotaTambahan = [];
  List<KegiatanData> daftarKegiatan = [KegiatanData()];

  final ImagePicker _picker = ImagePicker();

  List<File> fotoKegiatan = [];

  final List<String> stepTitles = ['Pelaksana', 'Kegiatan', 'Foto', 'Review'];

  @override
  void initState() {
    super.initState();

    _loadUser();
    _loadEditData();
  }

  Future<void> _loadUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        setState(() {
          namaUser = doc.data()?['nama'] ?? 'Pengguna';
        });
      }
    } catch (e) {
      print('ERROR LOAD USER');
      print(e);
    }
  }

  void _loadEditData() {
    if (widget.laporanData == null) return;

    final data = widget.laporanData!;

    /// anggota tambahan
    anggotaTambahan = List<String>.from(data['anggotaTambahan'] ?? []);

    /// kegiatan lama
    final kegiatanList = List<Map<String, dynamic>>.from(
      data['kegiatan'] ?? [],
    );

    daftarKegiatan = kegiatanList.map((item) {
      final kegiatan = KegiatanData();

      kegiatan.lokasiController.text = item['lokasi'] ?? '';

      kegiatan.bentukController.text = item['bentuk'] ?? '';

      kegiatan.hasilController.text = item['hasil'] ?? '';

      kegiatan.jamMulai = item['jamMulai'] ?? '00:00';

      kegiatan.jamSelesai = item['jamSelesai'] ?? '00:00';

      return kegiatan;
    }).toList();

    setState(() {});
  }

  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xffF4F4F4),

      appBar: AppBar(
        backgroundColor: const Color(0xffF4F4F4),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Input Kegiatan',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Step Indicator
            Row(
              children: List.generate(stepTitles.length, (index) {
                bool isActive = index == currentStep;
                bool isDone = index < currentStep;

                return Expanded(
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: isDone || isActive
                                  ? const Color(0xffE4B52C)
                                  : Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: isDone
                                  ? const Icon(Icons.check, color: Colors.white)
                                  : Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            stepTitles[index],
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      if (index != stepTitles.length - 1)
                        Expanded(
                          child: Container(
                            height: 3,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            color: index < currentStep
                                ? const Color(0xffE4B52C)
                                : Colors.grey.shade300,
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),

            const SizedBox(height: 30),

            Expanded(
              child: Container(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromRGBO(0, 0, 0, 0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildStepContent(),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                if (currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          currentStep--;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 55),
                        side: const BorderSide(color: Color(0xffE4B52C)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Kembali',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),

                if (currentStep > 0) const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (currentStep < 3) {
                        setState(() {
                          currentStep++;
                        });
                      } else {
                        // nanti simpan ke database di sini
                        kirimLaporan();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffE4B52C),
                      minimumSize: const Size(0, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      currentStep == 3 ? 'Kirim Laporan' : 'Lanjut',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (currentStep) {
      case 0:
        return _pelaksanaStep();

      case 1:
        return _kegiatanStep();

      case 2:
        return _fotoStep();

      case 3:
        return _reviewStep();

      default:
        return const SizedBox();
    }
  }

  Widget _pelaksanaStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pelaksana',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        const Text(
          'Tambahkan anggota yang ikut kegiatan',
          style: TextStyle(color: Colors.grey, fontSize: 15),
        ),

        const SizedBox(height: 24),

        // USER LOGIN
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffFFF8E6),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xffE4B52C)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xffE4B52C),
                child: Icon(Icons.person, color: Colors.white),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      namaUser,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const Text(
                      'Anda (otomatis login)',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Tambah Anggota',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: TextField(
                controller: anggotaController,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  hintText: 'Masukkan nama anggota',
                  prefixIcon: const Icon(Icons.person_add),
                  filled: true,
                  fillColor: const Color(0xffF7F7F7),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            ElevatedButton(
              onPressed: () {
                if (anggotaController.text.trim().isNotEmpty) {
                  setState(() {
                    anggotaTambahan.add(anggotaController.text.trim());

                    anggotaController.clear();
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffE4B52C),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Icon(Icons.add, color: Colors.black),
            ),
          ],
        ),

        const SizedBox(height: 18),

        if (anggotaTambahan.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: anggotaTambahan.map((nama) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffFFF8E6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xffE4B52C)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(width: 8),

                    GestureDetector(
                      onTap: () {
                        setState(() {
                          anggotaTambahan.remove(nama);
                        });
                      },
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

        const SizedBox(height: 18),
      ],
    );
  }

  Widget _kegiatanStep() {
    return Column(
      children: [
        ...daftarKegiatan.asMap().entries.map((entry) {
          int index = entry.key + 1;
          KegiatanData kegiatan = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xffEFEFEF)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kegiatan #$index',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Waktu Kegiatan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _timeField(
                        title: 'Jam Mulai',
                        value: kegiatan.jamMulai,
                        onTap: () async {
                          //tidak boleh edit jam

                          if (isEditMode) return;

                          TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime: const TimeOfDay(hour: 8, minute: 0),
                            builder: (context, child) {
                              return MediaQuery(
                                data: MediaQuery.of(
                                  context,
                                ).copyWith(alwaysUse24HourFormat: true),
                                child: child!,
                              );
                            },
                          );

                          if (picked != null) {
                            setState(() {
                              kegiatan.jamMulai =
                                  '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _timeField(
                        title: 'Jam Selesai',
                        value: kegiatan.jamSelesai,
                        onTap: () async {
                          if (isEditMode) return;

                          TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime: const TimeOfDay(hour: 17, minute: 0),
                            builder: (context, child) {
                              return MediaQuery(
                                data: MediaQuery.of(
                                  context,
                                ).copyWith(alwaysUse24HourFormat: true),
                                child: child!,
                              );
                            },
                          );

                          if (picked != null) {
                            setState(() {
                              kegiatan.jamSelesai =
                                  '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                const Text(
                  'Lokasi Kegiatan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 4),

                TextField(
                  controller: kegiatan.lokasiController,
                  scrollPadding: const EdgeInsets.only(bottom: 120),
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: 'Masukkan lokasi kegiatan',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    filled: true,
                    fillColor: const Color(0xffF7F7F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Bentuk Kegiatan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: kegiatan.bentukController,
                  scrollPadding: EdgeInsets.only(bottom: 120),
                  textInputAction: TextInputAction.done,

                  decoration: InputDecoration(
                    hintText: 'Contoh: Monitoring jaringan',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    filled: true,
                    fillColor: const Color(0xffF7F7F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Hasil Kegiatan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: kegiatan.hasilController,
                  minLines: 4,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Masukkan hasil kegiatan',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    filled: true,
                    fillColor: const Color(0xffF7F7F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                daftarKegiatan.add(KegiatanData());
              });
            },
            icon: const Icon(Icons.add),
            label: const Text('Tambah Kegiatan'),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xffE4B52C), width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    if (fotoKegiatan.length >= 3) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Maksimal 3 foto')));
      return;
    }

    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      setState(() {
        fotoKegiatan.add(File(pickedFile.path));
      });
    }
  }

  Future<List<String>> uploadFotoKegiatan() async {
    List<String> photoUrls = [];

    try {
      for (File image in fotoKegiatan) {
        final imageUrl = await CloudinaryService.uploadImage(image);

        if (imageUrl != null) {
          photoUrls.add(imageUrl);
        }
      }

      return photoUrls;
    } catch (e) {
      print('UPLOAD FOTO ERROR');
      print(e);

      return [];
    }
  }

  Widget _fotoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Dokumentasi',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        const Text(
          'Tambahkan foto kegiatan',
          style: TextStyle(color: Colors.grey, fontSize: 15),
        ),

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  _pickImage(ImageSource.camera);
                },
                icon: const Icon(Icons.camera_alt),
                label: const Text('Kamera'),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _pickImage(ImageSource.gallery);
                },
                icon: const Icon(Icons.photo),
                label: const Text('Galeri'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        if (fotoKegiatan.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xffF5F5F5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  size: 48,
                  color: Colors.grey,
                ),
                SizedBox(height: 12),
                Text('Belum ada foto', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),

        if (fotoKegiatan.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: fotoKegiatan.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.file(
                      fotoKegiatan[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),

                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          fotoKegiatan.removeAt(index);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _reviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Review Laporan',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        const Text(
          'Periksa kembali laporan sebelum dikirim',
          style: TextStyle(color: Colors.grey),
        ),

        const SizedBox(height: 24),

        // PELAKSANA
        const Text(
          'Pelaksana',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),

        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffFFF8E6),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xffE4B52C)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                namaUser,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              if (anggotaTambahan.isNotEmpty) ...[
                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: anggotaTambahan.map((anggota) {
                    return Chip(label: Text(anggota));
                  }).toList(),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),

        // KEGIATAN
        const Text(
          'Detail Kegiatan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),

        const SizedBox(height: 12),

        ...daftarKegiatan.asMap().entries.map((entry) {
          int index = entry.key + 1;
          KegiatanData kegiatan = entry.value;

          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xffEAEAEA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kegiatan #$index',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 12),

                _reviewItem(
                  'Waktu',
                  '${kegiatan.jamMulai} - ${kegiatan.jamSelesai}',
                ),

                _reviewItem('Lokasi', kegiatan.lokasiController.text),

                _reviewItem('Bentuk', kegiatan.bentukController.text),

                _reviewItem('Hasil', kegiatan.hasilController.text),
              ],
            ),
          );
        }),

        const SizedBox(height: 24),

        // FOTO
        const Text(
          'Dokumentasi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),

        const SizedBox(height: 12),

        if (fotoKegiatan.isEmpty) const Text('Belum ada foto'),

        if (fotoKegiatan.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: fotoKegiatan.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(fotoKegiatan[index], fit: BoxFit.cover),
              );
            },
          ),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _reviewItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Future<void> kirimLaporan() async {
    try {
      print('=== MULAI KIRIM ===');

      setState(() {
        isLoading = true;
      });

      User? user = FirebaseAuth.instance.currentUser;

      print('USER LOGIN: ${user?.email}');

      // LIST KEGIATAN
      List<Map<String, dynamic>> kegiatanList = daftarKegiatan.map((kegiatan) {
        return {
          'jamMulai': kegiatan.jamMulai,
          'jamSelesai': kegiatan.jamSelesai,
          'lokasi': kegiatan.lokasiController.text,
          'bentuk': kegiatan.bentukController.text,
          'hasil': kegiatan.hasilController.text,
        };
      }).toList();

      print('SAVE KE FIRESTORE');

      /// upload foto ke firebase storage
      List<String> photoUrls = [];

      if (fotoKegiatan.isNotEmpty) {
        photoUrls = await uploadFotoKegiatan();

        print('===================');
        print('PHOTO URLS');
        print(photoUrls);
        print('TOTAL FOTO = ${photoUrls.length}');
        print('===================');
      }

      /// ambil nama user otomatis
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .get();

      final namaUser = userDoc.data()?['nama'] ?? '-';

      final oldStatus = widget.laporanData?['status'] ?? '';
      String newStatus = 'pending_admin';

      /// jika admin
      if (oldStatus == 'revision_atasan') {
        newStatus = 'pending_atasan';
      } else if (oldStatus == 'revision_admin') {
        newStatus = 'pending_admin';
      }

      /// data laporan
      final laporanData = {
        'userId': user?.uid ?? '',
        'email': user?.email ?? '',
        'namaUser': namaUser,
        'anggotaTambahan': anggotaTambahan,
        'kegiatan': kegiatanList,
        'jumlahFoto': photoUrls.length,
        'fotoKegiatan': photoUrls,

        /// workflow
        'status': newStatus,

        /// reset revisi admin
        'catatanAdmin': '',
        'catatanAtasan': '',
        'editedByAdmin': false,
        'updatedAt': Timestamp.now(),
      };

      /// =======================
      /// MODE EDIT REVISION
      /// =======================
      if (widget.laporanId != null) {
        await FirebaseFirestore.instance
            .collection('laporan')
            .doc(widget.laporanId)
            .update(laporanData);

        print('=== UPDATE LAPORAN ===');
      }
      /// =======================
      /// MODE CREATE BARU
      /// =======================
      else {
        await FirebaseFirestore.instance.collection('laporan').add({
          ...laporanData,

          'validatedAt': null,
          'approvedAt': null,
          'createdAt': Timestamp.now(),
        });

        print('=== CREATE LAPORAN ===');
      }

      print('=== BERHASIL SIMPAN ===');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil dikirim'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      print('=== ERROR ===');
      print(e);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  Widget _timeField({
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isEditMode ? null : onTap,

      borderRadius: BorderRadius.circular(18),

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),

        decoration: BoxDecoration(
          /// beda warna kalau terkunci
          color: isEditMode ? Colors.grey.shade300 : const Color(0xffF7F7F7),

          borderRadius: BorderRadius.circular(18),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),

            const SizedBox(height: 4),

            Row(
              children: [
                Icon(
                  isEditMode ? Icons.lock : Icons.schedule,
                  color: const Color(0xffE4B52C),
                ),

                const SizedBox(width: 8),

                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
