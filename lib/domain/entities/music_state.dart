class MusicState {
  const MusicState({
    required this.trackId,
    required this.title,
    required this.artist,
    required this.durationMs,
    required this.positionMs,
    required this.isPlaying,
  });

  final String trackId;
  final String title;
  final String artist;
  final int durationMs;
  final int positionMs;
  final bool isPlaying;

  MusicState copyWith({
    String? trackId,
    String? title,
    String? artist,
    int? durationMs,
    int? positionMs,
    bool? isPlaying,
  }) {
    return MusicState(
      trackId: trackId ?? this.trackId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      durationMs: durationMs ?? this.durationMs,
      positionMs: positionMs ?? this.positionMs,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }
}
