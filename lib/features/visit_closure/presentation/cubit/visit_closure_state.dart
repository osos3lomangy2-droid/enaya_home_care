import 'package:equatable/equatable.dart';
import '../../domain/entities/visit_closure_entity.dart';

abstract class VisitClosureStateBase extends Equatable {
  const VisitClosureStateBase();

  @override
  List<Object?> get props => [];
}

class VisitClosureInitial extends VisitClosureStateBase {
  const VisitClosureInitial();
}

class VisitClosureLoading extends VisitClosureStateBase {
  const VisitClosureLoading();
}

class VisitClosureLoaded extends VisitClosureStateBase {
  final List<VisitClosureEntity> closures;
  final bool isSubmitting;
  final String? errorMessage;
  final String? receiptCode;
  final String? successMessage;
  final String? closedVisitName;
  final String? closedSignatureDate;

  const VisitClosureLoaded({
    required this.closures,
    this.isSubmitting = false,
    this.errorMessage,
    this.receiptCode,
    this.successMessage,
    this.closedVisitName,
    this.closedSignatureDate,
  });

  VisitClosureLoaded copyWith({
    List<VisitClosureEntity>? closures,
    bool? isSubmitting,
    String? errorMessage,
    String? receiptCode,
    String? successMessage,
    String? closedVisitName,
    String? closedSignatureDate,
    bool clearFeedback = false,
  }) {
    return VisitClosureLoaded(
      closures: closures ?? this.closures,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearFeedback ? null : (errorMessage ?? this.errorMessage),
      receiptCode: clearFeedback ? null : (receiptCode ?? this.receiptCode),
      successMessage: clearFeedback ? null : (successMessage ?? this.successMessage),
      closedVisitName: clearFeedback ? null : (closedVisitName ?? this.closedVisitName),
      closedSignatureDate: clearFeedback ? null : (closedSignatureDate ?? this.closedSignatureDate),
    );
  }

  @override
  List<Object?> get props => [
        closures,
        isSubmitting,
        errorMessage,
        receiptCode,
        successMessage,
        closedVisitName,
        closedSignatureDate,
      ];
}

class VisitClosureError extends VisitClosureStateBase {
  final String message;

  const VisitClosureError(this.message);

  @override
  List<Object?> get props => [message];
}

