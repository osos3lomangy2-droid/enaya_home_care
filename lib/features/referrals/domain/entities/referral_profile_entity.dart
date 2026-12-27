import 'package:equatable/equatable.dart';

class ReferralRecordItem extends Equatable {
  final int id;
  final String name;
  final String state;
  final double rewardAmount;
  final double discountAmount;

  const ReferralRecordItem({
    required this.id,
    required this.name,
    required this.state,
    required this.rewardAmount,
    required this.discountAmount,
  });

  factory ReferralRecordItem.fromJson(Map<String, dynamic> json) {
    return ReferralRecordItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      state: (json['state'] ?? 'pending_payment').toString(),
      rewardAmount: (json['referrer_reward_amount'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['referee_discount_amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [id, name, state, rewardAmount, discountAmount];
}

class ReferralProfileEntity extends Equatable {
  final int patientId;
  final String patientName;
  final String referralCode;
  final String shareLink;
  final int successfulReferralsCount;
  final bool isVip;
  final double walletBalance;
  final List<ReferralRecordItem> referrals;

  const ReferralProfileEntity({
    required this.patientId,
    required this.patientName,
    required this.referralCode,
    required this.shareLink,
    required this.successfulReferralsCount,
    required this.isVip,
    required this.walletBalance,
    this.referrals = const [],
  });

  factory ReferralProfileEntity.fromJson(Map<String, dynamic> json) {
    final rawList = (json['referrals'] as List<dynamic>? ?? []);
    return ReferralProfileEntity(
      patientId: (json['patient_id'] as num?)?.toInt() ?? 0,
      patientName: (json['patient_name'] ?? '').toString(),
      referralCode: (json['referral_code'] ?? 'REF-0000').toString(),
      shareLink: (json['share_link'] ?? '').toString(),
      successfulReferralsCount:
          (json['successful_referrals_count'] as num?)?.toInt() ?? 0,
      isVip: json['is_vip'] == true,
      walletBalance: (json['wallet_balance'] as num?)?.toDouble() ?? 0.0,
      referrals: rawList
          .whereType<Map<String, dynamic>>()
          .map(ReferralRecordItem.fromJson)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        patientId,
        patientName,
        referralCode,
        shareLink,
        successfulReferralsCount,
        isVip,
        walletBalance,
        referrals,
      ];
}
