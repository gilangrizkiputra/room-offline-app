import 'dart:convert';
import 'dart:typed_data';

import '../../domain/entities/payload_message.dart';
import '../../domain/entities/payload_types.dart';

const int voiceHeaderByte = 0xFF;

class PayloadCodec {
  const PayloadCodec();

  Uint8List encodeMessage(PayloadMessage message) {
    final jsonMap = {
      'type': message.type,
      'payload': message.payload,
    };
    final jsonString = jsonEncode(jsonMap);
    return Uint8List.fromList(utf8.encode(jsonString));
  }

  Uint8List encodeVoice(Uint8List rawBytes) {
    return Uint8List.fromList(<int>[voiceHeaderByte, ...rawBytes]);
  }

  PayloadMessage? decode(Uint8List bytes) {
    if (bytes.isEmpty) return null;
    if (bytes.first == voiceHeaderByte) {
      return PayloadMessage(
        type: PayloadTypes.voiceStream,
        voiceBytes: Uint8List.fromList(bytes.sublist(1)),
      );
    }
    try {
      final jsonString = utf8.decode(bytes);
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return PayloadMessage(
        type: jsonMap['type'] as String,
        payload: (jsonMap['payload'] as Map).cast<String, dynamic>(),
      );
    } catch (_) {
      return null;
    }
  }
}
