import 'package:pix_facil/core/pix/pix_key_type.dart';

/// Modelo de perfil de recebimento Pix (RF01–RF04).
class PixProfileModel {
  const PixProfileModel({
    required this.id,
    required this.label,
    required this.keyType,
    required this.pixKey,
    required this.merchantName,
    required this.merchantCity,
    required this.isDefault,
    required this.createdAt,
  });

  final String id;
  final String label;
  final PixKeyType keyType;
  final String pixKey;
  final String merchantName;
  final String merchantCity;
  final bool isDefault;
  final DateTime createdAt;

  factory PixProfileModel.fromJson(Map<String, dynamic> json) {
    return PixProfileModel(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      keyType: PixKeyType.fromCode(json['key_type']?.toString()),
      pixKey: json['pix_key']?.toString() ?? '',
      merchantName: json['merchant_name']?.toString() ?? '',
      merchantCity: json['merchant_city']?.toString() ?? '',
      isDefault: (json['is_default'] as num?) == 1 || json['is_default'] == true,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'label': label,
      'key_type': keyType.code,
      'pix_key': pixKey,
      'merchant_name': merchantName,
      'merchant_city': merchantCity,
      'is_default': isDefault ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  PixProfileModel copyWith({
    String? id,
    String? label,
    PixKeyType? keyType,
    String? pixKey,
    String? merchantName,
    String? merchantCity,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return PixProfileModel(
      id: id ?? this.id,
      label: label ?? this.label,
      keyType: keyType ?? this.keyType,
      pixKey: pixKey ?? this.pixKey,
      merchantName: merchantName ?? this.merchantName,
      merchantCity: merchantCity ?? this.merchantCity,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PixProfileModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
