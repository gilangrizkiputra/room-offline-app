import 'dart:typed_data';

import '../../domain/entities/discovered_host.dart';
import '../../domain/entities/incoming_payload.dart';
import '../../domain/entities/payload_message.dart';
import '../../domain/entities/peer.dart';
import '../../domain/repositories/nearby_repository.dart';
import '../datasources/nearby_service.dart';
import '../dtos/payload_codec.dart';

class NearbyRepositoryImpl implements NearbyRepository {
  NearbyRepositoryImpl(this._service);

  final NearbyService _service;
  final PayloadCodec _codec = const PayloadCodec();

  @override
  Stream<List<Peer>> get connectedPeers => _service.connectedPeers;

  @override
  Stream<List<DiscoveredHost>> get discoveredHosts => _service.discoveredHosts;

  @override
  Stream<List<Peer>> get connectionRequests => _service.connectionRequests;

  @override
  Stream<IncomingPayload> get payloads => _service.payloads;

  @override
  Future<void> acceptConnection(String endpointId) {
    return _service.acceptConnection(endpointId);
  }

  @override
  Future<void> disconnectPeer(String endpointId) {
    return _service.disconnectPeer(endpointId);
  }

  @override
  Future<void> rejectConnection(String endpointId) {
    return _service.rejectConnection(endpointId);
  }

  @override
  Future<void> sendBytes(List<String> receiverIds, Uint8List data) {
    return _service.sendBytes(receiverIds, data);
  }

  @override
  Future<void> sendPayload(List<String> receiverIds, PayloadMessage message) {
    return _service.sendBytes(receiverIds, _codec.encodeMessage(message));
  }

  @override
  Future<void> sendVoiceStream(List<String> receiverIds, Uint8List bytes) {
    return _service.sendBytes(receiverIds, _codec.encodeVoice(bytes));
  }

  @override
  Future<void> startAdvertising(String nickname) {
    return _service.startAdvertising(nickname);
  }

  @override
  Future<void> startDiscovery(String nickname) {
    return _service.startDiscovery(nickname);
  }

  @override
  Future<void> requestConnection(String nickname, String endpointId) {
    return _service.requestConnection(nickname, endpointId);
  }

  @override
  Future<void> stopAllEndpoints() {
    return _service.stopAllEndpoints();
  }
}
