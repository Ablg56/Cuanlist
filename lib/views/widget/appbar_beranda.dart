import 'package:flutter/material.dart';
import '../../palete/color_palet.dart';

// Wajib implement PreferredSizeWidget agar bisa dipasang di properti appBar:
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String namaUser;
  final String imageUrl;
  final VoidCallback onNotificationTap;

  const CustomAppBar({
    Key? key,
    required this.namaUser,
    required this.imageUrl,
    required this.onNotificationTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      shape: Border(
        bottom: BorderSide(color: ColorsPalet.bgAppbar, width: 1.0),
      ),
      backgroundColor: const Color.fromARGB(255, 250, 248, 255),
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
              child: CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(imageUrl),
              ),
            ),
            SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hallo,',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  namaUser,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const Spacer(), // Mendorong ikon ke ujung kanan jika diinginkan
            InkWell(
              onTap: () {
                // Aksi ketika ikon notifikasi ditekan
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
  }

  // Menentukan tinggi AppBar secara konsisten
  @override
  Size get preferredSize => const Size.fromHeight(67);
}
