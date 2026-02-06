import 'dart:async';
import 'dart:typed_data';

import 'package:nearby_connections/nearby_connections.dart';

import '../../domain/entities/discovered_host.dart';
import '../../domain/entities/incoming_payload.dart';
import '../../domain/entities/peer.dart';
import '../dtos/payload_codec.dart';

class NearbyService {
  NearbyService({required this.serviceId});

  final String serviceId;
  final Map<String, DiscoveredHost> _hosts = {};
  final Map<String, Peer> _pendingRequests = {};
  final Map<String, Peer> _connected = {};
  final PayloadCodec _payloadCodec = const PayloadCodec();

  final StreamController<List<DiscoveredHost>> _hostsController =
      StreamController.broadcast();
  final StreamController<List<Peer>> _requestsController =
      StreamController.broadcast();
  final StreamController<List<Peer>> _connectedController =
      StreamController.broadcast();
  final StreamController<IncomingPayload> _payloadController =
      StreamController.broadcast();

  Stream<List<DiscoveredHost>> get discoveredHosts => _hostsController.stream;
  Stream<List<Peer>> get connectionRequests => _requestsController.stream;
  Stream<List<Peer>> get connectedPeers => _connectedController.stream;
  Stream<IncomingPayload> get payloads => _payloadController.stream;

  Future<void> startAdvertising(String nickname) async {
    await Nearby().startAdvertising(
      nickname,
      Strategy.P2P_STAR,
      onConnectionInitiated: _handleConnectionInitiated,
      onConnectionResult: _handleConnectionResult,
      onDisconnected: _handleDisconnected,
      serviceId: serviceId,
    );
  }

  Future<void> startDiscovery(String nickname) async {
    await Nearby().startDiscovery(
      nickname,
      Strategy.P2P_STAR,
      onEndpointFound: _handleEndpointFound,
      onEndpointLost: _handleEndpointLost,
      serviceId: serviceId,
    );
  }

  Future<void> requestConnection(String nickname, String endpointId) async {
    await Nearby().requestConnection(
      nickname,
      endpointId,
      onConnectionInitiated: _handleConnectionInitiated,
      onConnectionResult: _handleConnectionResult,
      onDisconnected: _handleDisconnected,
    );
  }

  Future<void> stopAllEndpoints() async {
    await Nearby().stopAllEndpoints();
  }

  Future<void> acceptConnection(String endpointId) async {
    await Nearby().acceptConnection(
      endpointId,
      onPayLoadRecieved: _handlePayloadReceived,
      onPayloadTransferUpdate: (_, __) {},
    );
  }

  Future<void> rejectConnection(String endpointId) async {
    await Nearby().rejectConnection(endpointId);
  }

  Future<void> disconnectPeer(String endpointId) async {
    await Nearby().disconnectFromEndpoint(endpointId);
  }

  Future<void> sendBytes(List<String> receiverIds, Uint8List data) async {
    for (final id in receiverIds) {
      await Nearby().sendBytesPayload(id, data);
    }
  }

  void _handleEndpointFound(
    String endpointId,
    String endpointName,
    String serviceId,
  ) {
    _hosts[endpointId] = DiscoveredHost(
      id: endpointId,
      name: endpointName,
      listeners: 1 + (endpointId.hashCode.abs() % 4),
      signalPercent: 60 + (endpointId.hashCode.abs() % 35),
    );
    _emitHosts();
  }

  void _handleEndpointLost(String? endpointId) {
    if (endpointId == null) return;
    _hosts.remove(endpointId);
    _emitHosts();
  }

  void _handleConnectionInitiated(
    String endpointId,
    ConnectionInfo connectionInfo,
  ) {
    _pendingRequests[endpointId] = Peer(
      id: endpointId,
      nickname: connectionInfo.endpointName,
    );
    _emitRequests();
  }

  void _handleConnectionResult(String endpointId, Status status) {
    if (status == Status.CONNECTED) {
      final pending = _pendingRequests.remove(endpointId);
      if (pending != null) {
        _connected[endpointId] = pending;
      }
      _hosts.remove(endpointId);
      _emitHosts();
      _emitRequests();
      _emitConnected();
      return;
    }
    _pendingRequests.remove(endpointId);
    _emitRequests();
  }

  void _handleDisconnected(String endpointId) {
    _connected.remove(endpointId);
    _emitConnected();
  }

  void _handlePayloadReceived(String endpointId, Payload payload) {
    if (payload.type != PayloadType.BYTES || payload.bytes == null) return;
    final message = _payloadCodec.decode(payload.bytes!);
    if (message != null) {
      _payloadController.add(
        IncomingPayload(endpointId: endpointId, message: message),
      );
    }
  }

  void _emitHosts() => _hostsController.add(_hosts.values.toList());
  void _emitRequests() =>
      _requestsController.add(_pendingRequests.values.toList());
  void _emitConnected() => _connectedController.add(_connected.values.toList());
}
