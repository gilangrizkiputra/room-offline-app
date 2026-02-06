import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/connection_provider.dart';
import '../providers/voice_ptt_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/section_title.dart';
import '../widgets/status_pill.dart';
import '../widgets/track_card.dart';
import '../widgets/audio_waveform.dart';

class ClientConnectedScreen extends StatelessWidget {
  const ClientConnectedScreen({super.key, required this.nickname});

  final String nickname;

  @override
  Widget build(BuildContext context) {
    final connection = context.watch<ConnectionProvider>();
    final hostName = connection.selectedHost?.name ?? "Unknown Host";
    final hostId = connection.selectedHost?.id;
    final listeners = connection.connectedPeers
        .where((peer) => peer.id != hostId)
        .toList();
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
              _ClientHeader(
                nickname: nickname,
                isConnected: connection.isConnected,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!connection.isConnected) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.sync, color: Colors.white70),
                              const SizedBox(width: 8),
                              Text(
                                'Reconnecting to host...',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (connection.reconnectFailed) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded,
                                  color: Colors.white70),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Reconnect failed. Please rejoin the room.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: Colors.white70),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Row(
                        children: [
                          const Icon(Icons.wifi_tethering_rounded,
                              color: Colors.white70),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Connected to $hostName",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentPurple,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: () {},
                            child: const Text('Disconnect'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const TrackCard(
                        imageUrl:
                            'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?auto=format&fit=crop&w=800&q=80',
                        title: 'Summer Vibes',
                        artist: 'The Weekend Band',
                        progress: 0.45,
                        currentTime: '1:46',
                        totalTime: '4:05',
                        badgeLabel: 'Synced',
                        badgeIcon: Icons.circle,
                        badgeColor: AppTheme.accentGreen,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.music_note, color: Colors.white70),
                          const SizedBox(width: 8),
                          Text(
                            'Receiving from host',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      const SectionTitle(
                        title: 'Other Listeners',
                        icon: Icons.people,
                      ),
                      const SizedBox(height: 14),
                      for (final listener in listeners) ...[
                        _ListenerTile(
                          name: listener.nickname,
                          subtitle: 'Synced with host',
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
              const _MicDock(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClientHeader extends StatelessWidget {
  const _ClientHeader({required this.nickname, required this.isConnected});

  final String nickname;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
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
            label: isConnected ? 'Connected' : 'Reconnecting',
            color: isConnected ? AppTheme.accentGreen : AppTheme.accentYellow,
            icon: isConnected ? Icons.wifi : Icons.sync,
          ),
        ],
      ),
    );
  }
}

class _ListenerTile extends StatelessWidget {
  const _ListenerTile({required this.name, required this.subtitle});

  final String name;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withOpacity(0.15),
            child: Text(name.substring(0, 1)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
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

class _MicDock extends StatelessWidget {
  const _MicDock();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTapDown: (_) => context.read<VoicePttController>().startTalking(),
            onTapUp: (_) => context.read<VoicePttController>().stopTalking(),
            onTapCancel: () =>
                context.read<VoicePttController>().stopTalking(),
            child: Container(
            height: 88,
            width: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppTheme.accentPurple, AppTheme.accentBlue],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentPurple.withOpacity(0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: const Icon(Icons.mic, color: Colors.white, size: 36),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hold to talk',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          const AudioWaveform(height: 28),
        ],
      ),
    );
  }
}
