import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/connection_provider.dart';
import '../providers/permission_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/role_card.dart';
import 'client_discovery_screen.dart';
import 'host_mode_screen.dart';
import 'permission_screen.dart';

enum UserRole { host, client }

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final TextEditingController _nicknameController = TextEditingController();
  UserRole? _selectedRole;

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  bool get _canContinue {
    return _selectedRole != null && _nicknameController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final permission = context.watch<PermissionProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.backgroundTop,
              AppTheme.backgroundBottom,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    height: 78,
                    width: 78,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppTheme.accentPurple,
                          AppTheme.accentBlue,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.wifi_tethering_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'P2P Intercom',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Music Share & Voice Chat',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white.withOpacity(0.75),
                      ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Your Nickname',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white.withOpacity(0.85),
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _nicknameController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Enter your name...',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                RoleCard(
                  title: 'Host',
                  subtitle:
                      'Broadcast music and voice to multiple clients. Control connections and moderate users.',
                  icon: Icons.wifi_tethering_rounded,
                  accentColor: AppTheme.accentPurple,
                  isSelected: _selectedRole == UserRole.host,
                  onTap: () => setState(() => _selectedRole = UserRole.host),
                ),
                const SizedBox(height: 16),
                RoleCard(
                  title: 'Client',
                  subtitle:
                      'Connect to a host to receive music and participate in voice chat.',
                  icon: Icons.wifi,
                  accentColor: AppTheme.accentBlue,
                  isSelected: _selectedRole == UserRole.client,
                  onTap: () => setState(() => _selectedRole = UserRole.client),
                ),
                const SizedBox(height: 22),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    gradient: _canContinue
                        ? const LinearGradient(
                            colors: [
                              AppTheme.accentPurple,
                              AppTheme.accentBlue,
                            ],
                          )
                        : null,
                    color: _canContinue
                        ? null
                        : Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      if (_canContinue)
                        BoxShadow(
                          color: AppTheme.accentBlue.withOpacity(0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                    ],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: _canContinue
                        ? () {
                            final nickname = _nicknameController.text.trim();
                            context.read<ConnectionProvider>().setNickname(
                                  nickname,
                                );
                            if (!permission.granted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PermissionScreen(),
                                ),
                              );
                              return;
                            }
                            if (_selectedRole == UserRole.host) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      HostModeScreen(nickname: nickname),
                                ),
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ClientDiscoveryScreen(nickname: nickname),
                                ),
                              );
                            }
                          }
                        : null,
                    child: Text(
                      'Continue',
                      style: TextStyle(
                        color: _canContinue
                            ? Colors.white
                            : Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock, color: Colors.white70, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Secure P2P connection via Bluetooth/Wi-Fi Direct',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white.withOpacity(0.75),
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
    );
  }
}
