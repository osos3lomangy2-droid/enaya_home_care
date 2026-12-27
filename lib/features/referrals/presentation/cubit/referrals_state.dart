import 'package:equatable/equatable.dart';
import '../../domain/entities/referral_profile_entity.dart';

abstract class ReferralsState extends Equatable {
  const ReferralsState();

  @override
  List<Object?> get props => [];
}

class ReferralsInitial extends ReferralsState {
  const ReferralsInitial();
}

class ReferralsLoading extends ReferralsState {
  const ReferralsLoading();
}

class ReferralsLoaded extends ReferralsState {
  final ReferralProfileEntity profile;
  final bool isApplyingCode;
  final String? actionMessage;
  final String? actionError;

  const ReferralsLoaded({
    required this.profile,
    this.isApplyingCode = false,
    this.actionMessage,
    this.actionError,
  });

  ReferralsLoaded copyWith({
    ReferralProfileEntity? profile,
    bool? isApplyingCode,
    String? actionMessage,
    String? actionError,
  }) {
    return ReferralsLoaded(
      profile: profile ?? this.profile,
      isApplyingCode: isApplyingCode ?? this.isApplyingCode,
      actionMessage: actionMessage,
      actionError: actionError,
    );
  }

  @override
  List<Object?> get props => [profile, isApplyingCode, actionMessage, actionError];
}

class ReferralsError extends ReferralsState {
  final String message;

  const ReferralsError(this.message);

  @override
  List<Object?> get props => [message];
}
