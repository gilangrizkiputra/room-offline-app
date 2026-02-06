import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/connection_provider.dart';
import '../providers/music_sync_broadcaster.dart';
import '../providers/voice_ptt_controller.dart';
import '../providers/vox_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/client_tile.dart';
import '../widgets/connection_request_sheet.dart';
import '../widgets/section_title.dart';
import '../widgets/status_pill.dart';
import '../widgets/track_card.dart';
import '../widgets/audio_waveform.dart';

class HostModeScreen extends StatefulWidget {
  const HostModeScreen({super.key, required this.nickname});

  final String nickname;

  @override
  State<HostModeScreen> createState() => _HostModeScreenState();
}

class _HostModeScreenState extends State<HostModeScreen> {
  bool _syncStarted = false;

  @override
  Widget build(BuildContext context) {
    final connection = context.watch<ConnectionProvider>();
    final syncBroadcaster = context.read<MusicSyncBroadcaster>();
    if (connection.status != ConnectionStatus.broadcasting) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ConnectionProvider>().startHosting(widget.nickname);
      });
    }
    if (!_syncStarted && connection.isHosting) {
      _syncStarted = true;
      syncBroadcaster.start();
    }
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
              _HostHeader(
                nickname: widget.nickname,
                clientCount: connection.connectedPeers.length,
              ),
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const TrackCard(
                            imageUrl:
                                'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?auto=format&fit=crop&w=800&q=80',
                            title: 'Summer Vibes',
                            artist: 'The Weekend Band',
                            progress: 0.52,
                            currentTime: '2:04',
                            totalTime: '4:05',
                            badgeLabel: 'Synced',
                            badgeIcon: Icons.circle,
                            badgeColor: AppTheme.accentGreen,
                          ),
                          const SizedBox(height: 16),
                          const _PlaybackRow(),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.music_note,
                                  color: Colors.white70),
                              const SizedBox(width: 8),
                              Text(
                                'Broadcasting to all clients',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: Colors.white70),
                              ),
                            ],
                          ),
                          const SizedBox(height: 26),
                          const SectionTitle(
                            title: 'Connected Clients',
                            icon: Icons.people,
                          ),
                          const SizedBox(height: 12),
                          for (final client in connection.connectedPeers)
                            ClientTile(
                              name: client.nickname,
                              status: client.isMuted
                                  ? 'Muted'
                                  : 'Connected just now',
                              avatar: '🙂',
                              isMuted: client.isMuted,
                              onMute: () => connection.toggleMute(client),
                              onKick: () => connection.kickPeer(client),
                            ),
                        ],
                      ),
                    ),
                    const _MicDock(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentPurple,
        foregroundColor: Colors.white,
        onPressed: () => _showConnectionSheet(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Requests'),
      ),
    );
  }

  void _showConnectionSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const ConnectionRequestSheet(),
    );
  }
}

class _HostHeader extends StatelessWidget {
  const _HostHeader({required this.nickname, required this.clientCount});

  final String nickname;
  final int clientCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7A42FF), Color(0xFF5B2AF3)],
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
                  'Host Mode',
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
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.people, size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(
                      '$clientCount Clients Connected',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const StatusPill(
            label: 'Broadcasting',
            color: AppTheme.accentGreen,
            icon: Icons.circle,
          ),
        ],
      ),
    );
  }
}

class _PlaybackRow extends StatelessWidget {
  const _PlaybackRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _PlaybackButton(icon: Icons.file_upload),
        const SizedBox(width: 18),
        Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.accentPurple,
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentPurple.withOpacity(0.4),
                blurRadius: 18,
              ),
            ],
          ),
          child: const Icon(Icons.pause, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 18),
        _PlaybackButton(icon: Icons.play_arrow),
      ],
    );
  }
}

class _PlaybackButton extends StatelessWidget {
  const _PlaybackButton({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      width: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.1),
      ),
      child: Icon(icon, color: Colors.white70),
    );
  }
}

class _MicDock extends StatefulWidget {
  const _MicDock();

  @override
  State<_MicDock> createState() => _MicDockState();
}

class _MicDockState extends State<_MicDock> {
  bool _voxEnabled = false;

  @override
  Widget build(BuildContext context) {
    final vox = context.read<VoxController>();
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 26),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.25),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Manual PTT',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.white70),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: _voxEnabled,
                  onChanged: (value) async {
                    setState(() => _voxEnabled = value);
                    if (value) {
                      await vox.enable();
                    } else {
                      await vox.disable();
                    }
                  },
                  activeColor: AppTheme.accentPurple,
                ),
                const SizedBox(width: 12),
                Text(
                  'VOX Mode',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 6),
            GestureDetector(
              onTapDown: _voxEnabled
                  ? null
                  : (_) => context.read<VoicePttController>().startTalking(),
              onTapUp: _voxEnabled
                  ? null
                  : (_) => context.read<VoicePttController>().stopTalking(),
              onTapCancel: _voxEnabled
                  ? null
                  : () => context.read<VoicePttController>().stopTalking(),
              child: Container(
                height: 86,
                width: 86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppTheme.accentPurple, AppTheme.accentBlue],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentPurple.withOpacity(0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 34),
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
            const SizedBox(height: 6),
            Text(
              'Mic Level',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.white54),
            ),
            const SizedBox(height: 10),
            const AudioWaveform(height: 38),
          ],
        ),
      ),
    );
  }
}
