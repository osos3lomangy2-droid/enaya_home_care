import 'package:equatable/equatable.dart';

class HomeLabRequestEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String testPanel;
  final String testPanelName;
  final String phlebotomistName;
  final String scheduledDate;
  final String sampleBarcode;
  final int fastingHoursRequired;
  final String preparationInstructions;
  final String resultsSummary;
  final double totalPrice;
  final String state;
  final String stateName;
  final String notes;

  const HomeLabRequestEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.testPanel,
    required this.testPanelName,
    required this.phlebotomistName,
    required this.scheduledDate,
    required this.sampleBarcode,
    required this.fastingHoursRequired,
    required this.preparationInstructions,
    required this.resultsSummary,
    required this.totalPrice,
    required this.state,
    required this.stateName,
    required this.notes,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        testPanel,
        testPanelName,
        phlebotomistName,
        scheduledDate,
        sampleBarcode,
        fastingHoursRequired,
        preparationInstructions,
        resultsSummary,
        totalPrice,
        state,
        stateName,
        notes,
      ];
}

