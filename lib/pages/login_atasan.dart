import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'dashboard_atasan.dart';

class LoginAtasanPage extends StatefulWidget {
  const LoginAtasanPage({super.key});

  @override
  State<LoginAtasanPage> createState() => _LoginAtasanPageState();
}

class _LoginAtasanPageState extends State<LoginAtasanPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> loginAtasan() async {
    try {
      setState(() {
        isLoading = true;
      });

      // LOGIN FIREBASE AUTH
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      // AMBIL UID USER LOGIN
      String uid = userCredential.user!.uid;

      // CEK ROLE DI FIRESTORE
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      // KALAU DATA USER TIDAK ADA
      if (!userDoc.exists) {
        await FirebaseAuth.instance.signOut();

        throw FirebaseAuthException(code: 'user-data-not-found');
      }

      // AMBIL ROLE
      final data = userDoc.data() as Map<String, dynamic>;

      String role = data['role'] ?? '';
      bool isDeleted = data['isDeleted'] ?? false;

      // AKUN DINONAKTIFKAN
      if (isDeleted == true) {
        await FirebaseAuth.instance.signOut();

        throw FirebaseAuthException(code: 'account-deleted');
      }

      // CEK APAKAH ATASAN
      if (role != 'atasan') {
        await FirebaseAuth.instance.signOut();

        throw FirebaseAuthException(code: 'not-atasan');
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardAtasan()),
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Login gagal';

      if (e.code == 'user-not-found') {
        message = 'Akun tidak ditemukan';
      }

      if (e.code == 'wrong-password') {
        message = 'Password salah';
      }

      if (e.code == 'invalid-credential') {
        message = 'Email atau password salah';
      }

      if (e.code == 'not-atasan') {
        message = 'Anda bukan atasan';
      }

      if (e.code == 'user-data-not-found') {
        message = 'Data user tidak ditemukan';
      }

      if (e.code == 'account-deleted') {
        message = 'Akun anda sudah dinonaktifkan admin';
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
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
                                    text: 'ATASAN',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 22),

                            // USERNAME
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
                                onPressed: isLoading ? null : loginAtasan,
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
