import 'dart:convert';

class PayloadDto {
  const PayloadDto({
    required this.type,
    required this.payload,
  });

  final String type;
  final Map<String, dynamic> payload;

  Map<String, dynamic> toJson() => {
        'type': type,
        'payload': payload,
      };

  String encode() => jsonEncode(toJson());

  static PayloadDto fromJson(Map<String, dynamic> json) {
    return PayloadDto(
      type: json['type'] as String,
      payload: (json['payload'] as Map).cast<String, dynamic>(),
    );
  }
}
