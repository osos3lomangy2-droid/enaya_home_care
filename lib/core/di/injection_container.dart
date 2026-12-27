import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../theme/app_settings_cubit.dart';

// Auth Feature
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_or_register_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';

// Appointments Feature
import '../../features/appointments/data/datasources/appointment_remote_data_source.dart';
import '../../features/appointments/data/repositories/appointment_repository_impl.dart';
import '../../features/appointments/domain/repositories/appointment_repository.dart';
import '../../features/appointments/domain/usecases/book_appointment_usecase.dart';
import '../../features/appointments/domain/usecases/get_appointments_usecase.dart';
import '../../features/appointments/domain/usecases/get_doctors_usecase.dart';
import '../../features/appointments/presentation/cubit/appointments_cubit.dart';
import '../../features/appointments/presentation/cubit/booking_cubit.dart';

// Dashboard Feature
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';

// Medical Reports Feature
import '../../features/medical_reports/data/datasources/medical_reports_remote_data_source.dart';
import '../../features/medical_reports/data/repositories/medical_reports_repository_impl.dart';
import '../../features/medical_reports/domain/repositories/medical_reports_repository.dart';
import '../../features/medical_reports/presentation/cubit/medical_reports_cubit.dart';

// Prescriptions Feature
import '../../features/prescriptions/data/datasources/prescriptions_remote_data_source.dart';
import '../../features/prescriptions/data/repositories/prescriptions_repository_impl.dart';
import '../../features/prescriptions/domain/repositories/prescriptions_repository.dart';
import '../../features/prescriptions/presentation/cubit/prescriptions_cubit.dart';

// Invoices Feature
import '../../features/invoices/data/datasources/invoices_remote_data_source.dart';
import '../../features/invoices/data/repositories/invoices_repository_impl.dart';
import '../../features/invoices/domain/repositories/invoices_repository.dart';
import '../../features/invoices/presentation/cubit/invoices_cubit.dart';

// Consultations Feature
import '../../features/consultations/data/datasources/consultations_remote_data_source.dart';
import '../../features/consultations/data/repositories/consultations_repository_impl.dart';
import '../../features/consultations/domain/repositories/consultations_repository.dart';
import '../../features/consultations/presentation/cubit/consultations_cubit.dart';

// Vaccinations Feature
import '../../features/vaccinations/data/datasources/vaccinations_remote_data_source.dart';
import '../../features/vaccinations/data/repositories/vaccinations_repository_impl.dart';
import '../../features/vaccinations/domain/repositories/vaccinations_repository.dart';
import '../../features/vaccinations/presentation/cubit/vaccinations_cubit.dart';

// Family Members Feature
import '../../features/family_members/data/datasources/family_members_remote_data_source.dart';
import '../../features/family_members/data/repositories/family_members_repository_impl.dart';
import '../../features/family_members/domain/repositories/family_members_repository.dart';
import '../../features/family_members/presentation/cubit/family_members_cubit.dart';

// Care Packages Feature
import '../../features/care_packages/data/datasources/care_packages_remote_data_source.dart';
import '../../features/care_packages/data/repositories/care_packages_repository_impl.dart';
import '../../features/care_packages/domain/repositories/care_packages_repository.dart';
import '../../features/care_packages/presentation/cubit/care_packages_cubit.dart';

// Visit Closure Feature
import '../../features/visit_closure/data/datasources/visit_closure_remote_data_source.dart';
import '../../features/visit_closure/data/repositories/visit_closure_repository_impl.dart';
import '../../features/visit_closure/domain/repositories/visit_closure_repository.dart';
import '../../features/visit_closure/presentation/cubit/visit_closure_cubit.dart';

// Referrals & VIP Feature
import '../../features/referrals/data/datasources/referrals_remote_data_source.dart';
import '../../features/referrals/data/repositories/referrals_repository_impl.dart';
import '../../features/referrals/domain/repositories/referrals_repository.dart';
import '../../features/referrals/presentation/cubit/referrals_cubit.dart';

// Notifications Feature
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';

// Health Passport Feature
import '../../features/health_passport/data/datasources/health_passport_remote_data_source.dart';
import '../../features/health_passport/data/repositories/health_passport_repository_impl.dart';
import '../../features/health_passport/domain/repositories/health_passport_repository.dart';
import '../../features/health_passport/presentation/cubit/health_passport_cubit.dart';

// Patient Feedback Feature
import '../../features/patient_feedback/data/datasources/patient_feedback_remote_data_source.dart';
import '../../features/patient_feedback/data/repositories/patient_feedback_repository_impl.dart';
import '../../features/patient_feedback/domain/repositories/patient_feedback_repository.dart';
import '../../features/patient_feedback/presentation/cubit/patient_feedback_cubit.dart';

// Live Tracking Feature
import '../../features/live_tracking/data/datasources/live_tracking_remote_data_source.dart';
import '../../features/live_tracking/data/repositories/live_tracking_repository_impl.dart';
import '../../features/live_tracking/domain/repositories/live_tracking_repository.dart';
import '../../features/live_tracking/presentation/cubit/live_tracking_cubit.dart';

// Care Plans Feature
import '../../features/care_plans/data/datasources/care_plans_remote_data_source.dart';
import '../../features/care_plans/data/repositories/care_plans_repository_impl.dart';
import '../../features/care_plans/domain/repositories/care_plans_repository.dart';
import '../../features/care_plans/presentation/cubit/care_plans_cubit.dart';

// Equipment Loans Feature
import '../../features/equipment_loans/data/datasources/equipment_loans_remote_data_source.dart';
import '../../features/equipment_loans/data/repositories/equipment_loans_repository_impl.dart';
import '../../features/equipment_loans/domain/repositories/equipment_loans_repository.dart';
import '../../features/equipment_loans/presentation/cubit/equipment_loans_cubit.dart';

// Caregivers Feature
import '../../features/caregivers/data/datasources/caregivers_remote_data_source.dart';
import '../../features/caregivers/data/repositories/caregivers_repository_impl.dart';
import '../../features/caregivers/domain/repositories/caregivers_repository.dart';
import '../../features/caregivers/presentation/cubit/caregivers_cubit.dart';

// Home Lab Feature
import '../../features/home_lab/data/datasources/home_lab_remote_data_source.dart';
import '../../features/home_lab/data/repositories/home_lab_repository_impl.dart';
import '../../features/home_lab/domain/repositories/home_lab_repository.dart';
import '../../features/home_lab/presentation/cubit/home_lab_cubit.dart';

// Clinical Alerts Feature
import '../../features/clinical_alerts/data/datasources/clinical_alerts_remote_data_source.dart';
import '../../features/clinical_alerts/data/repositories/clinical_alerts_repository_impl.dart';
import '../../features/clinical_alerts/domain/repositories/clinical_alerts_repository.dart';
import '../../features/clinical_alerts/presentation/cubit/clinical_alerts_cubit.dart';

// Rehab Sessions Feature
import '../../features/rehab_sessions/data/datasources/rehab_sessions_remote_data_source.dart';
import '../../features/rehab_sessions/data/repositories/rehab_sessions_repository_impl.dart';
import '../../features/rehab_sessions/domain/repositories/rehab_sessions_repository.dart';
import '../../features/rehab_sessions/presentation/cubit/rehab_sessions_cubit.dart';

// Medical Consents Feature
import '../../features/medical_consents/data/datasources/medical_consents_remote_data_source.dart';
import '../../features/medical_consents/data/repositories/medical_consents_repository_impl.dart';
import '../../features/medical_consents/domain/repositories/medical_consents_repository.dart';
import '../../features/medical_consents/presentation/cubit/medical_consents_cubit.dart';

// Patient Tickets Feature
import '../../features/patient_tickets/data/datasources/patient_tickets_remote_data_source.dart';
import '../../features/patient_tickets/data/repositories/patient_tickets_repository_impl.dart';
import '../../features/patient_tickets/domain/repositories/patient_tickets_repository.dart';
import '../../features/patient_tickets/presentation/cubit/patient_tickets_cubit.dart';

// Clinical KPIs Feature
import '../../features/clinical_kpis/data/datasources/clinical_kpis_remote_data_source.dart';
import '../../features/clinical_kpis/data/repositories/clinical_kpis_repository_impl.dart';
import '../../features/clinical_kpis/domain/repositories/clinical_kpis_repository.dart';
import '../../features/clinical_kpis/presentation/cubit/clinical_kpis_cubit.dart';

final sl = GetIt.instance; // sl = Service Locator

Future<void> initDependencyInjection() async {
  //! External
  sl.registerLazySingleton<http.Client>(() => http.Client());

  //! Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<AppointmentRemoteDataSource>(
    () => AppointmentRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<MedicalReportsRemoteDataSource>(
    () => MedicalReportsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<PrescriptionsRemoteDataSource>(
    () => PrescriptionsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<InvoicesRemoteDataSource>(
    () => InvoicesRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<ConsultationsRemoteDataSource>(
    () => ConsultationsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<VaccinationsRemoteDataSource>(
    () => VaccinationsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<FamilyMembersRemoteDataSource>(
    () => FamilyMembersRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<CarePackagesRemoteDataSource>(
    () => CarePackagesRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<VisitClosureRemoteDataSource>(
    () => VisitClosureRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<ReferralsRemoteDataSource>(
    () => ReferralsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<HealthPassportRemoteDataSource>(
    () => HealthPassportRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<PatientFeedbackRemoteDataSource>(
    () => PatientFeedbackRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<LiveTrackingRemoteDataSource>(
    () => LiveTrackingRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<CarePlansRemoteDataSource>(
    () => CarePlansRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<EquipmentLoansRemoteDataSource>(
    () => EquipmentLoansRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<CaregiversRemoteDataSource>(
    () => CaregiversRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<HomeLabRemoteDataSource>(
    () => HomeLabRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<ClinicalAlertsRemoteDataSource>(
    () => ClinicalAlertsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<RehabSessionsRemoteDataSource>(
    () => RehabSessionsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<MedicalConsentsRemoteDataSource>(
    () => MedicalConsentsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<PatientTicketsRemoteDataSource>(
    () => PatientTicketsRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<ClinicalKpisRemoteDataSource>(
    () => ClinicalKpisRemoteDataSourceImpl(client: sl()),
  );

  //! Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AppointmentRepository>(
    () => AppointmentRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MedicalReportsRepository>(
    () => MedicalReportsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<PrescriptionsRepository>(
    () => PrescriptionsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<InvoicesRepository>(
    () => InvoicesRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ConsultationsRepository>(
    () => ConsultationsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<VaccinationsRepository>(
    () => VaccinationsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<FamilyMembersRepository>(
    () => FamilyMembersRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CarePackagesRepository>(
    () => CarePackagesRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<VisitClosureRepository>(
    () => VisitClosureRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ReferralsRepository>(
    () => ReferralsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<HealthPassportRepository>(
    () => HealthPassportRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<PatientFeedbackRepository>(
    () => PatientFeedbackRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<LiveTrackingRepository>(
    () => LiveTrackingRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CarePlansRepository>(
    () => CarePlansRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<EquipmentLoansRepository>(
    () => EquipmentLoansRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CaregiversRepository>(
    () => CaregiversRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<HomeLabRepository>(
    () => HomeLabRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ClinicalAlertsRepository>(
    () => ClinicalAlertsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<RehabSessionsRepository>(
    () => RehabSessionsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MedicalConsentsRepository>(
    () => MedicalConsentsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<PatientTicketsRepository>(
    () => PatientTicketsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ClinicalKpisRepository>(
    () => ClinicalKpisRepositoryImpl(remoteDataSource: sl()),
  );

  //! Use Cases
  sl.registerLazySingleton(() => LoginOrRegisterUseCase(sl()));
  sl.registerLazySingleton(() => GetDoctorsUseCase(sl()));
  sl.registerLazySingleton(() => GetAppointmentsUseCase(sl()));
  sl.registerLazySingleton(() => BookAppointmentUseCase(sl()));

  //! Cubits / Blocs (Factory: New instance whenever requested)
  sl.registerFactory(() => AuthCubit(loginOrRegisterUseCase: sl()));
  sl.registerFactory(() => AppointmentsCubit(getAppointmentsUseCase: sl()));
  sl.registerFactory(
    () => BookingCubit(
      getDoctorsUseCase: sl(),
      bookAppointmentUseCase: sl(),
    ),
  );
  sl.registerFactory(() => DashboardCubit());
  sl.registerFactory(() => MedicalReportsCubit(repository: sl()));
  sl.registerFactory(() => PrescriptionsCubit(repository: sl()));
  sl.registerFactory(() => InvoicesCubit(repository: sl()));
  sl.registerFactory(() => ConsultationsCubit(repository: sl()));
  sl.registerFactory(() => VaccinationsCubit(repository: sl()));
  sl.registerFactory(() => FamilyMembersCubit(repository: sl()));
  sl.registerFactory(() => CarePackagesCubit(repository: sl()));
  sl.registerFactory(() => VisitClosureCubit(repository: sl()));
  sl.registerFactory(() => ReferralsCubit(repository: sl()));
  sl.registerFactory(() => NotificationsCubit(repository: sl()));
  sl.registerFactory(() => HealthPassportCubit(repository: sl()));
  sl.registerFactory(() => PatientFeedbackCubit(repository: sl()));
  sl.registerFactory(() => LiveTrackingCubit(repository: sl()));
  sl.registerFactory(() => CarePlansCubit(repository: sl()));
  sl.registerFactory(() => EquipmentLoansCubit(repository: sl()));
  sl.registerFactory(() => CaregiversCubit(repository: sl()));
  sl.registerFactory(() => HomeLabCubit(repository: sl()));
  sl.registerFactory(() => ClinicalAlertsCubit(repository: sl()));
  sl.registerFactory(() => RehabSessionsCubit(repository: sl()));
  sl.registerFactory(() => MedicalConsentsCubit(repository: sl()));
  sl.registerFactory(() => PatientTicketsCubit(repository: sl()));
  sl.registerFactory(() => ClinicalKpisCubit(repository: sl()));
  sl.registerLazySingleton(() => AppSettingsCubit());
}
