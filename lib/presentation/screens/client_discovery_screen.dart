import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/connection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/host_list_tile.dart';
import '../widgets/section_title.dart';
import '../widgets/status_pill.dart';
import 'client_connecting_screen.dart';

class ClientDiscoveryScreen extends StatelessWidget {
  const ClientDiscoveryScreen({super.key, required this.nickname});

  final String nickname;

  @override
  Widget build(BuildContext context) {
    final connection = context.watch<ConnectionProvider>();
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
          child: Column(
            children: [
              _ClientHeader(nickname: nickname, status: connection.status),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle(
                        title: 'Available Hosts',
                        icon: Icons.wifi_tethering_rounded,
                      ),
                      const SizedBox(height: 16),
                      for (final host in connection.discoveredHosts)
                        HostListTile(
                          title: host.name,
                          listeners: '${host.listeners} listeners',
                          signal: '${host.signalPercent}%',
                          signalColor: host.signalPercent >= 75
                              ? AppTheme.accentGreen
                              : AppTheme.accentYellow,
                          onTap: () async {
                            await connection.connectToHost(host);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClientConnectingScreen(
                                  nickname: nickname,
                                  hostName: host.name,
                                ),
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 8),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.wifi_tethering_rounded,
                                    color: Colors.white70),
                                const SizedBox(width: 8),
                                Text(
                                  'Searching for hosts...',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Make sure Bluetooth and Location are enabled. The host must be broadcasting nearby.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.white70, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClientHeader extends StatelessWidget {
  const _ClientHeader({required this.nickname, required this.status});

  final String nickname;
  final ConnectionStatus status;

  String _statusLabel() {
    switch (status) {
      case ConnectionStatus.discovering:
        return 'Discovering';
      case ConnectionStatus.connecting:
        return 'Connecting';
      case ConnectionStatus.connected:
        return 'Connected';
      default:
        return 'Discovering';
    }
  }

  Color _statusColor() {
    switch (status) {
      case ConnectionStatus.connected:
        return AppTheme.accentGreen;
      case ConnectionStatus.connecting:
        return const Color(0xFFB8866C);
      default:
        return AppTheme.accentBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (status == ConnectionStatus.idle) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ConnectionProvider>().startDiscovery(nickname);
      });
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3358FF), Color(0xFF2B46C4)],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Client Mode',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  nickname,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          StatusPill(
            label: _statusLabel(),
            color: _statusColor(),
            icon: Icons.wifi_tethering_rounded,
          ),
        ],
      ),
    );
  }
}
