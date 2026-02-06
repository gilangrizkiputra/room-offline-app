import 'dart:typed_data';

import '../entities/discovered_host.dart';
import '../entities/incoming_payload.dart';
import '../entities/payload_message.dart';
import '../entities/peer.dart';

abstract class NearbyRepository {
  Future<void> startAdvertising(String nickname);
  Future<void> startDiscovery(String nickname);
  Future<void> requestConnection(String nickname, String endpointId);
  Future<void> stopAllEndpoints();
  Future<void> acceptConnection(String endpointId);
  Future<void> rejectConnection(String endpointId);
  Future<void> disconnectPeer(String endpointId);
  Stream<List<DiscoveredHost>> get discoveredHosts;
  Stream<List<Peer>> get connectionRequests;
  Stream<List<Peer>> get connectedPeers;
  Stream<IncomingPayload> get payloads;
  Future<void> sendPayload(List<String> receiverIds, PayloadMessage message);
  Future<void> sendVoiceStream(List<String> receiverIds, Uint8List bytes);
  Future<void> sendBytes(List<String> receiverIds, Uint8List data);
}
