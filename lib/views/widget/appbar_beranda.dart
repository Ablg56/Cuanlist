import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';
import '../../utils/greeting.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return AppBar(title: const Text('Silakan Login'));
    }

    String capitalizeWords(String text) {
      if (text.isEmpty) return text;
      return text
          .split(' ')
          .map((word) {
            if (word.isEmpty) return '';
            return word[0].toUpperCase() + word.substring(1).toLowerCase();
          })
          .join(' ');
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snap) {
        final data = snap.data?.data();

        final firestoreEmail = data?['email'] is String
            ? (data!['email'] as String).trim()
            : null;
        final email = user.email ?? firestoreEmail ?? '-';

        final firestoreName = data?['name'] is String
            ? (data!['name'] as String).trim()
            : null;

        final rawNama = (firestoreName != null && firestoreName.isNotEmpty)
            ? firestoreName
            : (user.displayName != null && user.displayName!.trim().isNotEmpty
                  ? user.displayName!.trim()
                  : email.split('@').first);

        final namaUser = capitalizeWords(rawNama);

        final firestorePhoto = data?['photoUrl'] is String
            ? (data!['photoUrl'] as String).trim()
            : null;
        final String? imageUrl =
            (firestorePhoto != null && firestorePhoto.isNotEmpty)
            ? firestorePhoto
            : ((user.photoURL?.trim().isNotEmpty ?? false)
                  ? user.photoURL!.trim()
                  : null);
        Widget ikonProfil() => const ColoredBox(
          color: Color(0xFF2B3A55),
          child: Center(
            child: Icon(Icons.person, size: 26, color: Colors.white70),
          ),
        );

        String namaTampilan(String nama) {
          final depan = firstName(nama);
          return depan.isNotEmpty ? depan : nama;
        }
        return AppBar(
          shape: Border(
            bottom: BorderSide(color: ColorsPalet.bgAppbar, width: 1.0),
          ),
          backgroundColor: ColorsPalet.backgroundLight,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          toolbarHeight: 70,
          title: Padding(
            padding: EdgeInsets.only(top: 5, bottom: 10, left: 6, right: 6),

            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: const Color.fromARGB(255, 88, 88, 88),
                  child: ClipOval(
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: imageUrl == null
                          ? ikonProfil()
                          : Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stack) =>
                                  ikonProfil(),
                              loadingBuilder: (context, child, progress) =>
                                  progress == null ? child : ikonProfil(),
                            ),
                    ),
                  ),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${timeGreeting(DateTime.now())},',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        namaTampilan(namaUser),
                        key: ValueKey(namaTampilan(namaUser)),
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    context.push('/notification');
                  },
                  child: Icon(
                    Icons.notifications_outlined,
                    color: Colors.black,
                    size: 30,
                  ),
                ),
                SizedBox(width: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(67);
}
