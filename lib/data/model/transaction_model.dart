import 'package:pix_facil/core/pix/pix_key_type.dart';
import 'package:pix_facil/data/model/transaction_item_model.dart';
import 'package:pix_facil/data/model/transaction_status.dart';

/// Modelo de cobrança Pix com snapshot imutável dos dados do recebedor
/// utilizados no momento da geração (Regra de negócio #3).
class TransactionModel {
  const TransactionModel({
    required this.id,
    this.pixProfileId,
    required this.receiverLabel,
    required this.receiverKeyType,
    required this.receiverPixKey,
    required this.receiverMerchantName,
    required this.receiverMerchantCity,
    required this.totalCents,
    required this.payload,
    required this.status,
    this.description,
    required this.createdAt,
    this.paidAt,
    this.items = const <TransactionItemModel>[],
  });

  final String id;
  final String? pixProfileId;
  final String receiverLabel;
  final PixKeyType receiverKeyType;
  final String receiverPixKey;
  final String receiverMerchantName;
  final String receiverMerchantCity;
  final int totalCents;
  final String payload;
  final TransactionStatus status;
  final String? description;
  final DateTime createdAt;
  final DateTime? paidAt;
  final List<TransactionItemModel> items;

  factory TransactionModel.fromJson(
    Map<String, dynamic> json, {
    List<TransactionItemModel> items = const <TransactionItemModel>[],
  }) {
    return TransactionModel(
      id: json['id']?.toString() ?? '',
      pixProfileId: json['pix_profile_id']?.toString(),
      receiverLabel: json['receiver_label']?.toString() ?? '',
      receiverKeyType:
          PixKeyType.fromCode(json['receiver_key_type']?.toString()),
      receiverPixKey: json['receiver_pix_key']?.toString() ?? '',
      receiverMerchantName: json['receiver_merchant_name']?.toString() ?? '',
      receiverMerchantCity: json['receiver_merchant_city']?.toString() ?? '',
      totalCents: (json['total_cents'] as num?)?.toInt() ?? 0,
      payload: json['payload']?.toString() ?? '',
      status: TransactionStatus.fromCode(json['status']?.toString()),
      description: json['description']?.toString(),
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      paidAt: json['paid_at'] != null
          ? DateTime.tryParse(json['paid_at'].toString())
          : null,
      items: items,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'pix_profile_id': pixProfileId,
      'receiver_label': receiverLabel,
      'receiver_key_type': receiverKeyType.code,
      'receiver_pix_key': receiverPixKey,
      'receiver_merchant_name': receiverMerchantName,
      'receiver_merchant_city': receiverMerchantCity,
      'total_cents': totalCents,
      'payload': payload,
      'status': status.code,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
    };
  }

  TransactionModel copyWith({
    String? id,
    String? pixProfileId,
    String? receiverLabel,
    PixKeyType? receiverKeyType,
    String? receiverPixKey,
    String? receiverMerchantName,
    String? receiverMerchantCity,
    int? totalCents,
    String? payload,
    TransactionStatus? status,
    String? description,
    DateTime? createdAt,
    DateTime? paidAt,
    bool clearPaidAt = false,
    List<TransactionItemModel>? items,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      pixProfileId: pixProfileId ?? this.pixProfileId,
      receiverLabel: receiverLabel ?? this.receiverLabel,
      receiverKeyType: receiverKeyType ?? this.receiverKeyType,
      receiverPixKey: receiverPixKey ?? this.receiverPixKey,
      receiverMerchantName: receiverMerchantName ?? this.receiverMerchantName,
      receiverMerchantCity: receiverMerchantCity ?? this.receiverMerchantCity,
      totalCents: totalCents ?? this.totalCents,
      payload: payload ?? this.payload,
      status: status ?? this.status,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
      items: items ?? this.items,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
