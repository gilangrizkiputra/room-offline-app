class Peer {
  const Peer({
    required this.id,
    required this.nickname,
    this.isHost = false,
    this.isMuted = false,
  });

  final String id;
  final String nickname;
  final bool isHost;
  final bool isMuted;

  Peer copyWith({
    String? id,
    String? nickname,
    bool? isHost,
    bool? isMuted,
  }) {
    return Peer(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      isHost: isHost ?? this.isHost,
      isMuted: isMuted ?? this.isMuted,
    );
  }
}
