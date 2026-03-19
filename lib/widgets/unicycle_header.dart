import 'package:flutter/material.dart';

class UniCycleHeader extends StatelessWidget {
  final bool showLogout;
  final VoidCallback? onLogout;

  const UniCycleHeader({
    super.key,
    this.showLogout = false,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF5F5F5),
      padding: const EdgeInsets.symmetric(horizontal: 85, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // LEFT: UNITEN logo always
          Image.asset(
            'assets/images/uniten_logo.png',
            height: 45,
          ),

          // CENTER: App Name + App Logo
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'UniCycle',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 8),
              Image.asset(
                'assets/images/unicycle_icon.png',
                height: 35,
              ),
            ],
          ),

          // RIGHT: Logout button OR empty space
          if (showLogout)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.black54, size: 22),
              onPressed: onLogout,
              tooltip: 'Logout',
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}