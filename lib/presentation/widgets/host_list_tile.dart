import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class HostListTile extends StatelessWidget {
  const HostListTile({
    super.key,
    required this.title,
    required this.listeners,
    required this.signal,
    required this.signalColor,
    required this.onTap,
  });

  final String title;
  final String listeners;
  final String signal;
  final Color signalColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [AppTheme.accentBlue, AppTheme.accentPurple],
              ),
            ),
            child: const Icon(
              Icons.wifi_tethering_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.people, size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(
                      listeners,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.wifi, size: 16, color: signalColor),
                    const SizedBox(width: 6),
                    Text(
                      signal,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: signalColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: onTap,
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }
}
