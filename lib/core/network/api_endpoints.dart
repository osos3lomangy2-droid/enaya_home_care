import '../config/app_config.dart';

/// نقاط نهاية واجهات برمجة تطبيقات الرعاية المنزلية (Odoo ERP API)
/// تُدار بيئات التشغيل (dev / staging / prod) مركزياً عبر AppConfig
class ApiEndpoints {
  static String? _customBaseUrl;

  /// عنوان خادم أودو النشط: أولوية لـ --dart-define=BASE_URL ثم العنوان المخصص ثم الافتراضي حسب المنصة
  static String get baseUrl {
    if (AppConfig.hasBaseUrlDefine) {
      return AppConfig.baseUrl;
    }
    final custom = _customBaseUrl?.trim();
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    return AppConfig.baseUrl;
  }

  static set baseUrl(String value) {
    final trimmed = value.trim();
    _customBaseUrl = trimmed.isEmpty ? null : trimmed;
  }

  static const String emulatorUrl = 'http://10.0.2.2:8079';
  static const String usbReverseUrl = 'http://127.0.0.1:8079';
  static const String localWifiUrl = 'http://172.16.1.27:8079';

  static String get ping => '$baseUrl/api/homecare/ping';
  static String get homeCareCatalog => '$baseUrl/api/homecare/catalog';
  static String get homeCareLeadsCapture => '$baseUrl/api/homecare/leads/capture';
  static String get homeCareCallbackRequest => '$baseUrl/api/homecare/callback-request';
  static String get homeCareLeads => '$baseUrl/api/homecare/leads';
  static String get homeCareBookings => '$baseUrl/api/homecare/bookings';
  static String get homeCareVisits => '$baseUrl/api/homecare/visits';
  static String get homeCareVisitStatus => '$baseUrl/api/homecare/visits/status';
  static String get homeCareLabRequests => '$baseUrl/api/homecare/lab-requests';
  static String get homeCareOmnichannelScreenPop => '$baseUrl/api/homecare/omnichannel/screen-pop';
  static String get homeCareCsTickets => '$baseUrl/api/homecare/cs/tickets';
  static String get homeCareCampaignStats => '$baseUrl/api/homecare/campaigns/stats';
  static String get login => '$baseUrl/api/homecare/auth/login';
  static String get staffLogin => '$baseUrl/api/homecare/auth/staff-login';
  static String get requestOtp => '$baseUrl/api/homecare/auth/request-otp';
  static String get verifyOtp => '$baseUrl/api/homecare/auth/verify-otp';
  static String get registerPushDevice => '$baseUrl/api/homecare/notifications/register-device';
  static String get doctors => '$baseUrl/api/homecare/doctors';
  static String get nurses => '$baseUrl/api/homecare/nurses';
  static String get registerPatient => '$baseUrl/api/homecare/patients/register';
  static String get appointments => '$baseUrl/api/homecare/appointments';
  static String get recordVitals => '$baseUrl/api/homecare/vitals/record';
  static String get patients => '$baseUrl/api/homecare/patients';
  static String get saveConsultation => '$baseUrl/api/homecare/appointments/consultation';
  static String get recentVitals => '$baseUrl/api/homecare/vitals/recent';
  static String get homeCareFieldVisits => '$baseUrl/api/homecare/visits';
  static String get homeCareFieldVisitsStatus => '$baseUrl/api/homecare/visits/status';
  static String get medicalReports => '$baseUrl/api/homecare/medical-reports';
  static String medicalReportDownload(int id) => '$baseUrl/api/homecare/medical-reports/$id/download';
  static String get prescriptions => '$baseUrl/api/homecare/prescriptions';
  static String get prescriptionRefill => '$baseUrl/api/homecare/prescriptions/refill-request';
  static String get invoices => '$baseUrl/api/homecare/invoices';
  static String get invoicePay => '$baseUrl/api/homecare/invoices/pay';
  static String get consultations => '$baseUrl/api/homecare/consultations';
  static String get consultationMessages => '$baseUrl/api/homecare/consultations/messages';
  static String get vaccinations => '$baseUrl/api/homecare/vaccinations';
  static String get vaccinationSchedule => '$baseUrl/api/homecare/vaccinations/schedule';
  static String get familyMembers => '$baseUrl/api/homecare/family-members';
  static String get carePackages => '$baseUrl/api/homecare/care-packages';
  static String get bookPackageSession => '$baseUrl/api/homecare/care-packages/book-session';
  static String get pendingVisitClosures => '$baseUrl/api/homecare/visits/pending-closures';
  static String get closeAndSignVisit => '$baseUrl/api/homecare/visits/close-and-sign';
  static String get notifications => '$baseUrl/api/homecare/notifications';
  static String get notificationMarkRead => '$baseUrl/api/homecare/notifications/mark-read';
  static String get healthPassport => '$baseUrl/api/homecare/health-passport';
  static String get healthPassportDownload => '$baseUrl/api/homecare/health-passport/download';
  static String get pendingFeedbacks => '$baseUrl/api/homecare/feedback/pending';
  static String get submitFeedback => '$baseUrl/api/homecare/feedback/submit';
  static String get activeTracking => '$baseUrl/api/homecare/tracking/active';
  static String get activeCarePlan => '$baseUrl/api/homecare/care-plans/active';
  static String get activeEquipmentLoans => '$baseUrl/api/homecare/equipment-loans/active';
  static String get requestEquipmentMaintenance => '$baseUrl/api/homecare/equipment-loans/maintenance-request';
  static String get caregiverRequests => '$baseUrl/api/homecare/caregiver-requests';
  static String get bookCaregiver => '$baseUrl/api/homecare/caregiver-requests/book';
  static String get homeLabRequests => '$baseUrl/api/homecare/lab-requests';
  static String get bookHomeLab => '$baseUrl/api/homecare/lab-requests';
  static String get clinicalAlerts => '$baseUrl/api/homecare/clinical-alerts';
  static String get acknowledgeClinicalAlert => '$baseUrl/api/homecare/clinical-alerts/acknowledge';
  static String get rehabSessions => '$baseUrl/api/homecare/rehab-sessions';
  static String get bookRehabSession => '$baseUrl/api/homecare/rehab-sessions/book';
  static const String medicalConsents = '/api/homecare/medical-consents';
  static const String signMedicalConsent = '/api/homecare/medical-consents/sign';
  static const String patientTickets = '/api/homecare/cs/tickets';
  static const String createPatientTicket = '/api/homecare/cs/tickets';
  static const String clinicalKpis = '/api/homecare/clinical-kpis';
  static const String publishClinicalKpi = '/api/homecare/clinical-kpis/publish';

  // Standalone Alalameya Home Care Direct Endpoints (:8079)
  static String get homeCarePing => '$baseUrl/api/homecare/ping';
  static String get homeCareDoorstepOtp => '$baseUrl/api/homecare/visits/doorstep-otp/verify';
  static String get homeCareShuttleTrips => '$baseUrl/api/homecare/driver/shuttle-trips';
  static String get homeCareShuttleStopAction => '$baseUrl/api/homecare/driver/shuttle-stop/action';
  static String get homeCareFamilyCareLog => '$baseUrl/api/homecare/family/care-log';
  static String get homeCarePackageRenew => '$baseUrl/api/homecare/packages/renew';
  static String get homeCarePackageSubscribe => '$baseUrl/api/homecare/packages/subscribe';
  static String get homeCareLeadWebhook => '$baseUrl/api/homecare/webhooks/lead';
  static String get homeCareZatcaInvoices => '$baseUrl/api/homecare/invoices';
  static String get homeCareZatcaPay => '$baseUrl/api/homecare/invoices/pay';
  static String get homeCareNurseKit => '$baseUrl/api/homecare/nurse-kit';
  static String get homeCareNurseKitConsume => '$baseUrl/api/homecare/nurse-kit/consume';
  static String get homeCareNews2 => '$baseUrl/api/homecare/vitals/news2';
  static String get homeCareFieldSos => '$baseUrl/api/homecare/field/sos';
  static String get homeCareMedsSchedule => '$baseUrl/api/homecare/meds/schedule';
  static String get homeCareMedsMarkGiven => '$baseUrl/api/homecare/meds/mark-given';
  static String get homeCareWhatsappTrigger => '$baseUrl/api/homecare/whatsapp/trigger';
  static String get homeCareCaregiverHandover => '$baseUrl/api/homecare/caregiver/handover';
  static String get homeCareAssessmentToPackage => '$baseUrl/api/homecare/visits/assessment-to-package';
  static String get homeCareStaffPreference => '$baseUrl/api/homecare/patients/staff-preference';
  static String get homeCareFamilyWallet => '$baseUrl/api/homecare/family/wallet';
  static String get homeCarePackageFreeze => '$baseUrl/api/homecare/packages/freeze';
  static String get homeCareReferralApply => '$baseUrl/api/homecare/referral/apply';
  static String get homeCareRecurringVisits => '$baseUrl/api/homecare/visits/recurring';
  static String get homeCareStaffDigitalId => '$baseUrl/api/homecare/staff/digital-id';
  static String get homeCareOfflineSyncBatch => '$baseUrl/api/homecare/offline/sync-batch';
  static String get homeCareExecutiveSummary => '$baseUrl/api/homecare/executive/mobile-summary';
  static String get homeCareLabColdChain => '$baseUrl/api/homecare/lab/cold-chain';
  static String get homeCareComplianceVault => '$baseUrl/api/homecare/compliance/vault';
  static String get homeCareExecutiveDigest => '$baseUrl/api/homecare/executive/digest';
  static String get homeCareAssetRecovery => '$baseUrl/api/homecare/medical-assets/recovery';
  static String get homeCareShuttleAutoCluster => '$baseUrl/api/homecare/driver/shuttle/auto-cluster';
  static String get homeCareVisitConfirm => '$baseUrl/api/homecare/visits/confirm';
  static String get homeCareVisitOutcome => '$baseUrl/api/homecare/visits/outcome';
  static String get homeCareVisitScheduleNext => '$baseUrl/api/homecare/visits/schedule-next';
  static String get homeCareVisitVerifyCheckin => '$baseUrl/api/homecare/visits/verify-checkin';
  static String homeCarePatientReferral(int patientId) =>
      '$baseUrl/api/homecare/patient/$patientId/referral';
  static String get homeCareReferralsApply => '$baseUrl/api/homecare/referrals/apply';
}
