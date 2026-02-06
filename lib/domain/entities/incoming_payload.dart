import 'payload_message.dart';

class IncomingPayload {
  const IncomingPayload({
    required this.endpointId,
    required this.message,
  });

  final String endpointId;
  final PayloadMessage message;
}
