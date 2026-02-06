import 'dart:typed_data';

class PayloadMessage {
  const PayloadMessage({
    required this.type,
    this.payload = const {},
    this.voiceBytes,
  });

  final String type;
  final Map<String, dynamic> payload;
  final Uint8List? voiceBytes;
}
