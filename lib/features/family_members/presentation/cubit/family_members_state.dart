import 'package:equatable/equatable.dart';
import '../../domain/entities/family_member_entity.dart';

abstract class FamilyMembersState extends Equatable {
  const FamilyMembersState();

  @override
  List<Object?> get props => [];
}

class FamilyMembersInitial extends FamilyMembersState {}

class FamilyMembersLoading extends FamilyMembersState {}

class FamilyMembersLoaded extends FamilyMembersState {
  final List<FamilyMemberEntity> members;
  final bool isAdding;
  final String? feedbackMessage;

  const FamilyMembersLoaded({
    required this.members,
    this.isAdding = false,
    this.feedbackMessage,
  });

  FamilyMembersLoaded copyWith({
    List<FamilyMemberEntity>? members,
    bool? isAdding,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
  }) {
    return FamilyMembersLoaded(
      members: members ?? this.members,
      isAdding: isAdding ?? this.isAdding,
      feedbackMessage: clearFeedbackMessage ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [members, isAdding, feedbackMessage];
}

class FamilyMembersError extends FamilyMembersState {
  final String message;

  const FamilyMembersError(this.message);

  @override
  List<Object?> get props => [message];
}

