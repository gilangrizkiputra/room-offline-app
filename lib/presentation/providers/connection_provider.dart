import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/discovered_host.dart';
import '../../domain/entities/peer.dart';
import '../../domain/repositories/nearby_repository.dart';

enum ConnectionStatus {
  idle,
  discovering,
  connecting,
  connected,
  broadcasting,
}

class ConnectionProvider extends ChangeNotifier {
  ConnectionProvider(this._nearbyRepository);

  final NearbyRepository _nearbyRepository;
  StreamSubscription<List<DiscoveredHost>>? _hostsSub;
  StreamSubscription<List<Peer>>? _requestsSub;
  StreamSubscription<List<Peer>>? _connectedSub;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  bool _reconnectFailed = false;

  List<Peer> _connectedPeers = const [];
  List<Peer> _connectionRequests = const [];
  List<DiscoveredHost> _discoveredHosts = const [];
  DiscoveredHost? _selectedHost;
  String _nickname = '';
  ConnectionStatus _status = ConnectionStatus.idle;
  final Set<String> _mutedPeers = {};

  List<Peer> get connectedPeers => _connectedPeers;
  List<Peer> get connectionRequests => _connectionRequests;
  List<DiscoveredHost> get discoveredHosts => _discoveredHosts;
  DiscoveredHost? get selectedHost => _selectedHost;
  String get nickname => _nickname;
  ConnectionStatus get status => _status;
  bool get isHosting => _status == ConnectionStatus.broadcasting;
  bool get isDiscovering => _status == ConnectionStatus.discovering;
  bool get isConnected => _status == ConnectionStatus.connected;
  bool get reconnectFailed => _reconnectFailed;
  bool isMuted(String endpointId) => _mutedPeers.contains(endpointId);

  void setNickname(String nickname) {
    _nickname = nickname;
    notifyListeners();
  }

  Future<void> startHosting(String nickname) async {
    _nickname = nickname;
    _status = ConnectionStatus.broadcasting;
    notifyListeners();
    _bindStreams();
    await _nearbyRepository.startAdvertising(nickname);
  }

  Future<void> startDiscovery(String nickname) async {
    _nickname = nickname;
    _status = ConnectionStatus.discovering;
    notifyListeners();
    _bindStreams();
    await _nearbyRepository.startDiscovery(nickname);
  }

  Future<void> connectToHost(DiscoveredHost host) async {
    _selectedHost = host;
    _status = ConnectionStatus.connecting;
    _reconnectFailed = false;
    notifyListeners();
    await _nearbyRepository.requestConnection(_nickname, host.id);
  }

  void markConnected() {
    _status = ConnectionStatus.connected;
    notifyListeners();
  }

  Future<void> stopAll() async {
    _status = ConnectionStatus.idle;
    _cancelReconnect();
    notifyListeners();
    await _nearbyRepository.stopAllEndpoints();
  }

  Future<void> acceptRequest(Peer peer) async {
    await _nearbyRepository.acceptConnection(peer.id);
  }

  Future<void> rejectRequest(Peer peer) async {
    await _nearbyRepository.rejectConnection(peer.id);
  }

  Future<void> kickPeer(Peer peer) async {
    await _nearbyRepository.disconnectPeer(peer.id);
  }

  void toggleMute(Peer peer) {
    if (_mutedPeers.contains(peer.id)) {
      _mutedPeers.remove(peer.id);
    } else {
      _mutedPeers.add(peer.id);
    }
    _connectedPeers = _applyMuteState(_connectedPeers);
    notifyListeners();
  }

  void _bindStreams() {
    _hostsSub ??= _nearbyRepository.discoveredHosts.listen((hosts) {
      _discoveredHosts = hosts;
      notifyListeners();
    });
    _requestsSub ??= _nearbyRepository.connectionRequests.listen((requests) {
      _connectionRequests = requests;
      if (_status == ConnectionStatus.connecting && _selectedHost != null) {
        for (final request in requests) {
          _nearbyRepository.acceptConnection(request.id);
        }
      }
      notifyListeners();
    });
    _connectedSub ??= _nearbyRepository.connectedPeers.listen((peers) {
      _connectedPeers = _applyMuteState(peers);
      if (_status == ConnectionStatus.connecting && peers.isNotEmpty) {
        _status = ConnectionStatus.connected;
        _cancelReconnect();
      }
      if (_status == ConnectionStatus.connected &&
          peers.isEmpty &&
          _selectedHost != null &&
          !isHosting) {
        _startReconnect();
      }
      notifyListeners();
    });
  }

  List<Peer> _applyMuteState(List<Peer> peers) {
    return peers
        .map((peer) => peer.copyWith(isMuted: _mutedPeers.contains(peer.id)))
        .toList();
  }

  void _startReconnect() {
    if (_reconnectTimer != null) return;
    _status = ConnectionStatus.connecting;
    _reconnectAttempts = 0;
    _reconnectFailed = false;
    notifyListeners();
    _reconnectTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      _reconnectAttempts += 1;
      if (_reconnectAttempts > 6) {
        _cancelReconnect();
        _status = ConnectionStatus.idle;
        _reconnectFailed = true;
        notifyListeners();
        return;
      }
      final host = _selectedHost;
      if (host == null) return;
      await _nearbyRepository.requestConnection(_nickname, host.id);
    });
  }

  void _cancelReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  @override
  void dispose() {
    _hostsSub?.cancel();
    _requestsSub?.cancel();
    _connectedSub?.cancel();
    _cancelReconnect();
    super.dispose();
  }
}
