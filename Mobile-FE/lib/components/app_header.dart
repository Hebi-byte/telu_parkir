import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  static const maroon = Color(0xFFB7192B);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      child: Row(
        children: [
          SvgPicture.asset(
            'assets/login/full_Logo.svg',
            width: 145,
            semanticsLabel: 'Logo Tel-U Parkir',
          ),
          const Spacer(),
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Belum ada notifikasi baru.')),
            ),
            icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF342626), size: 25),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 5),
          CircleAvatar(
            radius: 17,
            backgroundColor: const Color(0xFFE8D8D5),
            child: const Icon(Icons.person, color: maroon, size: 21),
          ),
        ],
      ),
    );
  }
}
