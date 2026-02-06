import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../providers/permission_provider.dart';
import '../theme/app_theme.dart';

class PermissionScreen extends StatelessWidget {
  const PermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final permission = context.watch<PermissionProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.backgroundTop, AppTheme.backgroundBottom],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Enable Permissions',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'We need Bluetooth, Location, Microphone, and Notifications to keep the intercom running offline.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 28),
                _PermissionTile(
                  icon: Icons.bluetooth,
                  title: 'Bluetooth',
                  subtitle: 'Discover and connect to nearby devices.',
                ),
                const SizedBox(height: 14),
                _PermissionTile(
                  icon: Icons.location_on,
                  title: 'Location',
                  subtitle: 'Required by Android for nearby discovery.',
                ),
                const SizedBox(height: 14),
                _PermissionTile(
                  icon: Icons.mic,
                  title: 'Microphone',
                  subtitle: 'Talk to your room with PTT/VOX.',
                ),
                const SizedBox(height: 14),
                _PermissionTile(
                  icon: Icons.notifications_active,
                  title: 'Notifications',
                  subtitle: 'Keep the app running in the background.',
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: permission.requesting
                      ? null
                      : () => permission.requestAll(),
                  child: Text(
                    permission.requesting
                        ? 'Requesting...'
                        : 'Grant Permissions',
                  ),
                ),
                const SizedBox(height: 12),
                if (permission.hasRequested && !permission.granted)
                  Text(
                    'Permissions not granted. Enable them in Settings.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.white70),
                  ),
                if (permission.hasRequested && !permission.granted)
                  TextButton(
                    onPressed: openAppSettings,
                    child: const Text('Open Settings'),
                  ),
                if (permission.granted)
                  Text(
                    'All permissions granted. You can continue.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.white70),
                  ),
                if (permission.granted)
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Continue'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppTheme.accentPurple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
