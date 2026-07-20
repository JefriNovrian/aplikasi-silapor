import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'dashboard_anggota.dart';

class LoginAnggotaPage extends StatefulWidget {
  const LoginAnggotaPage({super.key});

  @override
  State<LoginAnggotaPage> createState() => _LoginAnggotaPageState();
}

class _LoginAnggotaPageState extends State<LoginAnggotaPage> {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> loginAnggota() async {
    try {
      setState(() {
        isLoading = true;
      });

      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      final uid = userCredential.user!.uid;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!userDoc.exists) {
        await FirebaseAuth.instance.signOut();

        throw FirebaseAuthException(code: 'user-data-not-found');
      }

      final data = userDoc.data() as Map<String, dynamic>;

      final role = data['role'] ?? '';
      final isDeleted = data['isDeleted'] ?? false;

      // AKUN DIHAPUS ADMIN
      if (isDeleted == true) {
        await FirebaseAuth.instance.signOut();

        throw FirebaseAuthException(code: 'account-deleted');
      }

      // PASTIKAN ROLE ANGGOTA
      if (role != 'anggota') {
        await FirebaseAuth.instance.signOut();

        throw FirebaseAuthException(code: 'not-anggota');
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardAnggota()),
      );
    } on FirebaseAuthException catch (e) {
      String pesan = 'Login gagal';

      if (e.code == 'user-not-found') {
        pesan = 'Email tidak ditemukan';
      } else if (e.code == 'wrong-password') {
        pesan = 'Password salah';
      } else if (e.code == 'invalid-email') {
        pesan = 'Format email salah';
      } else if (e.code == 'invalid-credential') {
        pesan = 'Email atau password salah';
      } else if (e.code == 'account-deleted') {
        pesan = 'Akun anda sudah dinonaktifkan admin';
      } else if (e.code == 'not-anggota') {
        pesan = 'Akun ini bukan anggota';
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(pesan)));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND FULL
          SizedBox(
            width: double.infinity,
            height: MediaQuery.of(context).size.height,
            child: Image.asset(
              'lib/assets/halaman_login.png',
              fit: BoxFit.cover,
            ),
          ),

          // OVERLAY PUTIH TIPIS
          Container(color: Colors.white.withValues(alpha: 0.25)),

          SafeArea(
            child: ScrollConfiguration(
              behavior: const MaterialScrollBehavior().copyWith(
                overscroll: false,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      // LOGO PRESISI
                      Align(
                        alignment: Alignment.topLeft,
                        child: Image.asset(
                          'lib/assets/Presisi.png',
                          width: 180,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // CARD LOGIN
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(35),
                        ),

                        child: Column(
                          children: [
                            // LOGO TENGAH
                            Image.asset('lib/assets/logo.png', width: 85),

                            const SizedBox(height: 10),

                            // JUDUL
                            const Text(
                              'Selamat\nDatang!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                height: 1.1,
                              ),
                            ),

                            const SizedBox(height: 12),

                            // ROLE LOGIN
                            const Text.rich(
                              TextSpan(
                                text: 'Anda Login Sebagai ',
                                style: TextStyle(
                                  fontSize: 19,
                                  color: Colors.black87,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'ANGGOTA',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 22),

                            // EMAIL
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Email',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            TextField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: 'Masukkan Email',
                                filled: true,
                                fillColor: const Color(0xFFF2E8B8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 22,
                                ),
                              ),
                            ),

                            const SizedBox(height: 28),

                            // PASSWORD
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Password',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            TextField(
                              controller: passwordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                hintText: 'Masukkan password',
                                filled: true,
                                fillColor: const Color(0xFFF2E8B8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 22,
                                ),
                              ),
                            ),

                            const SizedBox(height: 35),

                            // BUTTON LOGIN
                            SizedBox(
                              width: double.infinity,
                              height: 65,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF4BF18),
                                  foregroundColor: Colors.black,
                                  elevation: 6,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(40),
                                  ),
                                ),
                                onPressed: isLoading ? null : loginAnggota,
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.black,
                                      )
                                    : const Text(
                                        'Login',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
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
          ),
        ],
      ),
    );
  }
}
