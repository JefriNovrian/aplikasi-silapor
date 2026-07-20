import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_page.dart';
import 'dashboard_admin.dart';
import 'dashboard_anggota.dart';
import 'dashboard_atasan.dart';

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),

      builder: (context, snapshot) {
        // LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // BELUM LOGIN
        if (!snapshot.hasData) {
          return const HomePage();
        }

        // SUDAH LOGIN
        final user = snapshot.data!;

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),

          builder: (context, userSnapshot) {
            // LOADING DATA USER
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // DATA USER TIDAK ADA
            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              FirebaseAuth.instance.signOut();

              return const HomePage();
            }

            final userData = userSnapshot.data!.data() as Map<String, dynamic>;

            final role = userData['role'] ?? '';

            // ROLE ADMIN
            if (role == 'admin') {
              return const DashboardAdmin();
            }

            // ROLE ANGGOTA
            if (role == 'anggota') {
              return const DashboardAnggota();
            }

            // ROLE ATASAN
            if (role == 'atasan') {
              return const DashboardAtasan();
            }

            // ROLE TIDAK DIKENALI
            FirebaseAuth.instance.signOut();

            return const HomePage();
          },
        );
      },
    );
  }
}
