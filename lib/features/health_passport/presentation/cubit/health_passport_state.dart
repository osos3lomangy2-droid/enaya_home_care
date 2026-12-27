import 'package:equatable/equatable.dart';
import '../../domain/entities/health_passport_entity.dart';

abstract class HealthPassportState extends Equatable {
  const HealthPassportState();

  @override
  List<Object?> get props => [];
}

class HealthPassportInitial extends HealthPassportState {
  const HealthPassportInitial();
}

class HealthPassportLoading extends HealthPassportState {
  const HealthPassportLoading();
}

class HealthPassportLoaded extends HealthPassportState {
  final HealthPassportEntity passport;
  final bool isDownloading;
  final String? previewDocument;
  final String? errorMessage;

  const HealthPassportLoaded({
    required this.passport,
    this.isDownloading = false,
    this.previewDocument,
    this.errorMessage,
  });

  HealthPassportLoaded copyWith({
    HealthPassportEntity? passport,
    bool? isDownloading,
    String? previewDocument,
    String? errorMessage,
    bool clearFeedback = false,
  }) {
    return HealthPassportLoaded(
      passport: passport ?? this.passport,
      isDownloading: isDownloading ?? this.isDownloading,
      previewDocument:
          clearFeedback ? null : (previewDocument ?? this.previewDocument),
      errorMessage: clearFeedback ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        passport,
        isDownloading,
        previewDocument,
        errorMessage,
      ];
}

class HealthPassportError extends HealthPassportState {
  final String message;

  const HealthPassportError(this.message);

  @override
  List<Object?> get props => [message];
}

