import 'package:flutter/material.dart';
import 'package:earnjoy/core/theme.dart';

class GreetingHeader extends StatelessWidget {
  final String name;

  const GreetingHeader({super.key, required this.name});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final displayName = name.trim().isEmpty ? 'Kamu' : name.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_greeting()}, $displayName',
          style: AppText.headline.copyWith(fontSize: 21),
        ),
        const SizedBox(height: 2),
        const Text(
          'Yuk, lanjutkan progresmu hari ini!',
          style: AppText.body,
        ),
      ],
    );
  }
}
