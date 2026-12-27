/// نظام إدارة وتوحيد جميع نصوص التطبيق لدعم تعدد اللغات (العربية والإنجليزية)
/// وسهولة التعديل المركزي دون الحاجة لتغيير النصوص داخل الشاشات مباشرة.
class AppStrings {
  // اللغة الافتراضية
  static bool isArabic = true;

  // طريقة للتبديل بين اللغتين
  static void setLocale(bool arabic) {
    isArabic = arabic;
  }

  static String tr(String ar, String en) => isArabic ? ar : en;
  static String get currencyLabel => isArabic ? 'ر.س' : 'SAR';

  // 1. العناوين العامة والتعريفية (Brand & Header)
  static String get appName => isArabic ? 'العالمية للرعاية المنزلية' : 'Alalameya Home Care';
  static String get appFullName => isArabic ? 'العالمية للرعاية المنزلية المتكاملة' : 'Alalameya Integrated Home Care';
  static String get hospitalTitle => isArabic ? 'العالمية للرعاية المنزلية' : 'Alalameya Home Care';
  static String get outpatientSub => isArabic ? 'التمريض والعلاج الطبيعي والمرافق بالمنزل' : 'Home Nursing, Physio & Caregiver';
  static String get rehabSub => isArabic ? 'الرعاية المنزلية والتأهيل الحركي' : 'Home Care & Mobility Rehab';

  // 2. تسجيل الدخول والحساب (Auth & Login)
  static String get loginCardTitle => isArabic ? 'تسجيل الدخول / فتح ملف رعاية منزلية' : 'Login / Home Care File Access';
  static String get phoneLabel => isArabic ? 'رقم الهاتف / الجوال' : 'Phone / Mobile Number';
  static String get nameLabel => isArabic ? 'اسم المريض (للتسجيل الجديد)' : 'Patient Name (for registration)';
  static String get nationalIdLabel => isArabic ? 'رقم الهوية / الإقامة (اختياري)' : 'National ID / Iqama (Optional)';
  static String get loginButton => isArabic ? 'دخول تطبيق الرعاية المنزلية' : 'Enter Home Care App';
  static String get logout => isArabic ? 'تسجيل الخروج' : 'Logout';
  static String get logoutConfirm => isArabic ? 'هل أنت متأكد من رغبتك في تسجيل الخروج؟' : 'Are you sure you want to logout?';
  static String get encryptedBadge => isArabic ? 'مشفر ومحمي 256-bit' : '256-bit Encrypted & Secure';
  static String get loginWelcomeTitle => isArabic ? 'أهلاً بك في العالمية للرعاية المنزلية' : 'Welcome to Alalameya Home Care';
  static String get loginWelcomeSub => isArabic ? 'بوابتك الطبية للتمريض، العلاج الطبيعي، المرافق والطبيب بالمنزل' : 'Your Gateway for Home Nursing, Physio, Caregiver & Home Doctor';
  static String get quickLoginMobile => isArabic ? 'الدخول السريع برقم الجوال' : 'Quick Mobile Login';
  static String get secureVerificationBadge => isArabic ? 'تحقق آمن' : 'Secure Verification';
  static String get loginMobileSubtitle => isArabic ? 'أدخل رقم الجوال المسجل في ملفك الطبي لتلقي رمز الدخول المباشر.' : 'Enter registered mobile number to receive your direct login code.';
  static String get saudiCode => '+966';
  static String get rememberMobile => isArabic ? 'تذكر رقم الجوال' : 'Remember Mobile Number';
  static String get sendOtpButton => isArabic ? 'إرسال رمز التحقق الطبي' : 'Send Medical Verification Code';
  static String get enterMrnOption => isArabic ? 'أو الدخول برقم الملف الطبي (MRN)' : 'Or login with Medical Record (MRN)';
  static String get mrnLabel => isArabic ? 'رقم الملف الطبي' : 'Medical Record No. (MRN)';
  static String get patientSupportTitle => isArabic ? 'مساعدة المريض والأسرة' : 'Patient & Family Support';
  static String get patientSupportSub => isArabic ? 'فريق خدمة وتنسيق رعاية المرضى متاح 24/7 لخدمتكم' : 'Care coordination team available 24/7';

  // 2.1 رمز التحقق الطبي (OTP Verification)
  static String get otpScreenTitle => isArabic ? 'رمز التحقق الطبي' : 'Medical Verification Code';
  static String get otp2faBadge => isArabic ? 'التحقق بخطوتين (2FA)' : 'Two-Factor Auth (2FA)';
  static String get trustedSystemBadge => isArabic ? 'نظام موثوق' : 'Trusted System';
  static String get extendedCarePortal => isArabic ? 'بوابة المرضى ورعاية كبار السن' : 'Patients & Senior Care Portal';
  static String get otpHeaderTitle => isArabic ? 'تأكيد تسجيل الدخول الآمن' : 'Confirm Secure Login';
  static String get otpHeaderSub => isArabic ? 'تم إرسال رمز تحقق طبي مكوّن من 6 أرقام في رسالة نصية قصيرة (SMS) إلى:' : 'A 6-digit medical verification code was sent via SMS to:';
  static String get changeMobile => isArabic ? 'تعديل طريقة الدخول أو الرقم؟' : 'Change login method or phone?';
  static String get otpExplanation => isArabic ? 'الخانات واضحة ومكبرة لتسهيل الإدخال المباشر' : 'Enlarged fields for effortless direct input';
  static String get resendIn => isArabic ? 'إعادة إرسال الرمز خلال ' : 'Resend code in ';
  static String get seconds => isArabic ? ' ثانية' : ' seconds';
  static String get resendSms => isArabic ? 'إعادة الإرسال عبر SMS' : 'Resend via SMS';
  static String get voiceCall => isArabic ? 'اتصال صوتي بديل' : 'Alternative Voice Call';
  static String get confirmLogin => isArabic ? 'تأكيد ومتابعة الدخول' : 'Confirm & Proceed';
  static String get otpInvalid => isArabic ? 'رمز التحقق غير صحيح، يرجى إدخال الرمز المرسل إلى جوالك.' : 'Invalid code. Please enter the verification code sent to your phone.';
  static String get troubleReceivingOtp => isArabic ? 'تواجه صعوبة في استلام الرمز؟' : 'Trouble receiving your code?';
  static String get troubleReceivingOtpSub => isArabic ? 'فريق خدمة المرضى والتمريض متواجد لمساعدتك هاتفياً أو عبر المحادثة الفورية.' : 'Our nursing & patient team is ready to assist you by phone or chat.';

  // 3. إعدادات الخادم والشبكة (Server & Network)
  static String get serverSettingsTooltip => isArabic ? 'إعدادات الاتصال بالخادم' : 'Server Connection Settings';
  static String get serverSettingsTitle => isArabic ? 'إعدادات الاتصال بالخادم' : 'Server Connection Settings';
  static String get odooBaseUrl => isArabic ? 'عنوان خادم العالمية للرعاية المنزلية (Server URL):' : 'Home Care Server URL:';
  static String get quickPresets => isArabic ? 'خيارات سريعة:' : 'Quick Presets:';
  static String get presetWifi => isArabic ? 'Wi-Fi محلي (172.16.1.27)' : 'Local Wi-Fi (172.16.1.27)';
  static String get presetUsb => isArabic ? 'USB (127.0.0.1)' : 'USB (127.0.0.1)';
  static String get presetEmulator => isArabic ? 'محاكي (10.0.2.2)' : 'Emulator (10.0.2.2)';
  static String get testConnection => isArabic ? 'فحص الاتصال بالخادم' : 'Test Server Connection';
  static String get testingConnection => isArabic ? 'جاري الفحص...' : 'Testing connection...';
  static String get connectionSuccess => isArabic ? 'تم الاتصال بنجاح بالخادم! (200 OK)' : 'Connected successfully! (200 OK)';
  static String get connectionFailed => isArabic ? 'فشل الاتصال: ' : 'Connection failed: ';
  static String get serverSavedSnackbar => isArabic ? 'تم ضبط الخادم على: ' : 'Server configured to: ';

  // 4. القائمة الرئيسية ولوحة التحكم (Dashboard & Navigation - 5 Tabs)
  static String get tabHome => isArabic ? 'الرئيسية' : 'Home';
  static String get tabAppointments => isArabic ? 'مواعيدي' : 'Appointments';
  static String get tabMyHealth => isArabic ? 'سجلي الطبي' : 'My Health';
  static String get tabServices => isArabic ? 'الخدمات' : 'Services';
  static String get tabMyInvoices => isArabic ? 'المدفوعات والإيصالات' : 'Payments & Receipts';
  static String get tabMyAccount => isArabic ? 'حسابي' : 'My Account';

  // التسميات التوافقية السابقة
  static String get tabOverview => isArabic ? 'الرئيسية' : 'Home';
  static String get tabExtendedCare => isArabic ? 'خطة الرعاية المنزلية' : 'Home Care Plan';
  static String get tabBookAppointment => isArabic ? 'حجز زيارة منزلية' : 'Book Home Visit';
  static String get tabMyAppointments => isArabic ? 'مواعيدي' : 'Appointments';
  static String get tabVitals => isArabic ? 'المؤشرات الحيوية' : 'Vital Signs';
  static String get tabProfile => isArabic ? 'حسابي' : 'My Account';
  static String get realTimeSync => isArabic ? 'محدث لحظياً' : 'Live Synced';
  static String get refreshData => isArabic ? 'تحديث البيانات' : 'Refresh Data';
  static String get badgeAdmitted => isArabic ? 'رعاية نشطة' : 'Active Care';

  // أقسام حسابي الأربعة
  static String get sectionMyData => isArabic ? 'بياناتي' : 'My Data';
  static String get sectionSettings => isArabic ? 'الإعدادات' : 'Settings';
  static String get sectionHelp => isArabic ? 'المساعدة والتواصل' : 'Help & Support';
  static String get sectionLogout => isArabic ? 'تسجيل الخروج' : 'Logout';
  static String get insuranceCardTitle => isArabic ? 'باقة الرعاية المنزلية' : 'Home Care Subscription';
  static String get insuranceProvider => isArabic ? 'نوع الباقة' : 'Package Type';
  static String get insurancePolicy => isArabic ? 'رقم الاشتراك' : 'Subscription No.';
  static String get insuranceCoverage => isArabic ? 'الزيارات المتبقية' : 'Remaining Visits';
  static String get notificationsTitle => isArabic ? 'إشعارات المواعيد والأدوية' : 'Appointment & Medicine Alerts';
  static String get notificationsSub => isArabic ? 'تلقي تنبيهات المواعيد وتحديثات الملف الطبي' : 'Receive reminders & updates';
  static String get contactHospitalPhone => isArabic ? 'الاتصال بمنسق الرعاية (920000000)' : 'Call Care Coordinator (920000000)';
  static String get contactHospitalWhatsapp => isArabic ? 'التواصل عبر واتساب الطبي' : 'Medical WhatsApp Support';
  static String get faqTitle => isArabic ? 'الأسئلة الشائعة وإرشادات الرعاية' : 'FAQ & Care Guidelines';
  static String get privacyPolicyTitle => isArabic ? 'سياسة الخصوصية وأمن البيانات' : 'Privacy & Data Security';

  // الفواتير والدفع الإلكتروني
  static String get invoicesSummary => isArabic ? 'الملخص المالي والفواتير' : 'Financial Summary & Invoices';
  static String get totalDue => isArabic ? 'إجمالي المبلغ المستحق' : 'Total Amount Due';
  static String get noInvoicesDue => isArabic ? 'الدفع يتم مسبقاً بالبطاقة (مدى/فيزا) أو نقداً قبل بدء الزيارة — جميع زياراتك مسددة.' : 'All visits are prepaid by card or cash before service starts.';
  static String get paidInvoices => isArabic ? 'الفواتير المسددة السابقة' : 'Past Paid Invoices';
  static String get payNow => isArabic ? 'سداد الآن' : 'Pay Now';
  static String get downloadPdf => isArabic ? 'تحميل الفاتورة PDF' : 'Download Invoice PDF';
  static String get dueImmediate => isArabic ? 'مستحق السداد الفوري' : 'Immediate Payment Due';
  static String get newInvoice => isArabic ? 'فاتورة جديدة' : 'New Invoice';
  static String get dueDate => isArabic ? 'تاريخ الاستحقاق:' : 'Due Date:';
  static String get invoiceReference => isArabic ? 'مرجع الفاتورة:' : 'Invoice Reference:';
  static String get statement => isArabic ? 'البيان:' : 'Description:';
  static String get payViaMadaApplePay => isArabic ? 'سداد عبر مدى / أبل باي / سداد' : 'Pay via Mada / Apple Pay / SADAD';
  static String get supportedPaymentMethods => isArabic ? 'وسائل الدفع الإلكتروني المعتمدة والمشفرة' : 'Approved & Encrypted Payment Methods';
  static String get samaCompliance => isArabic ? 'جميع المعاملات المالية متوافقة مع متطلبات البنك المركزي السعودي ومعايير الأمان المالي' : 'Compliant with Saudi Central Bank (SAMA) financial security standards';
  static String get cashierInstructionsTitle => isArabic ? 'السداد المكتبي والتحويل البنكي الرسمي' : 'Cashier & Bank Transfer';
  static String get cashierInstructionsBody => isArabic
      ? 'يمكنك أيضاً سداد الفواتير عبر أجهزة نقاط البيع (مدى) عند وصول الفريق الميداني، أو عبر التحويل البنكي المعتمد لحساب العالمية للرعاية المنزلية.'
      : 'You can also pay via Mada POS upon home visit arrival or via official Alalameya Home Care bank transfer.';
  static String get ibanLabel => isArabic ? 'الحساب البنكي الرسمي للعالمية للرعاية المنزلية (IBAN)' : 'Official Alalameya Home Care IBAN';
  static String get copyIban => isArabic ? 'نسخ رقم الآيبان' : 'Copy IBAN';
  static String get ibanCopied => isArabic ? 'تم نسخ رقم الآيبان بنجاح' : 'IBAN copied to clipboard';
  static String get selectPaymentMethod => isArabic ? 'اختر وسيلة الدفع المناسبة' : 'Select Payment Method';
  static String get paymentProcessing => isArabic ? 'جاري معالجة العملية بأمان...' : 'Processing secure payment...';
  static String get paymentSuccessful => isArabic ? 'تم السداد بنجاح!' : 'Payment Successful!';
  static String get receiptTitle => isArabic ? 'إيصال سداد إلكتروني معتمد' : 'Official Electronic Payment Receipt';
  static String get transactionNumber => isArabic ? 'رقم العملية:' : 'Transaction No:';
  static String get paymentDate => isArabic ? 'وقت وتاريخ السداد:' : 'Payment Date:';
  static String get confirmPaymentSar => isArabic ? 'تأكيد ودفع ' : 'Confirm & Pay ';

  // 5. بطاقة المريض والخدمات السريعة (Patient Info & Services)
  static String get welcome => isArabic ? 'مرحباً بك، ' : 'Welcome, ';
  static String get medicalFile => isArabic ? 'الملف الطبي: ' : 'MRN: ';
  static String get bloodGroup => isArabic ? 'فصيلة الدم' : 'Blood Group';
  static String get bloodGroupLabel => isArabic ? 'فصيلة الدم: ' : 'Blood: ';

  static String formatBloodGroup(String? bg) {
    if (bg == null || bg.isEmpty || bg == '--') return '--';
    return '\u200E$bg\u200E';
  }
  static String get phone => isArabic ? 'الهاتف: ' : 'Phone: ';
  static String get age => isArabic ? 'العمر: ' : 'Age: ';
  static String get years => isArabic ? ' سنة' : ' years';
  static String get quickServices => isArabic ? 'الخدمات الطبية السريعة' : 'Quick Medical Services';
  static String get bookConsultation => isArabic ? 'حجز زيارة منزلية' : 'Book Home Visit';
  static String get bookConsultationSub => isArabic ? 'كشف مع الأطباء' : 'Doctor Consultation';
  static String get myPrescriptions => isArabic ? 'مواعيدي والروشتات' : 'Appointments & Rx';
  static String get myPrescriptionsSub => isArabic ? 'سجل الزيارات والعلاج' : 'Visits & Prescription History';
  static String get extendedCareCardTitle => isArabic ? 'الرعاية المنزلية' : 'Home Care';
  static String get extendedCareCardSub => isArabic ? 'متابعة الخطة العلاجية والتأهيل' : 'Home Care & Rehab Tracking';
  static String get customerService => isArabic ? 'خدمة العملاء' : 'Customer Care';
  static String get customerServiceSub => isArabic ? 'الدعم والمساعدة' : 'Support & Help';
  static String get customerServiceDialogTitle => isArabic ? 'العالمية للرعاية المنزلية' : 'Alalameya Home Care';
  static String get customerServiceDialogBody => isArabic
      ? 'للاستفسار عن خدمات الرعاية المنزلية والباقات يرجى الاتصال على:\n920000000 أو التواصل عبر الواتساب الموحد.'
      : 'For home care services & packages inquiries, please call:\n920000000 or reach us via WhatsApp.';
  static String get notAdmittedMsg => isArabic
      ? 'لا توجد خطة رعاية منزلية نشطة حالياً.'
      : 'Patient does not currently have an active home care plan.';

  // 6. الرعاية المنزلية والعلامات الحيوية (Home Care & Vitals)
  static String get stayDays => isArabic ? ' أيام متابعة منزلية' : ' Days in Home Care';
  static String get supervisingDoctor => isArabic ? 'الطبيب المشرف: ' : 'Supervising Doctor: ';
  static String get targetCarePlan => isArabic ? 'خطة الرعاية المنزلية المستهدفة' : 'Target Home Care Plan';
  static String get vitalsLogTitle => isArabic ? 'سجل المؤشرات الحيوية الدورية' : 'Periodic Vital Signs Log';
  static String get readingsCount => isArabic ? ' قراءات' : ' Readings';
  static String get noVitalsYet => isArabic ? 'لم يتم تسجيل قراءات مؤشرات حيوية بعد لهذه الزيارة المنزلية.' : 'No vital signs recorded for this home care visit yet.';
  
  // شارات وحالات المؤشرات (Vital Status Badges)
  static String get statusStable => isArabic ? 'طبيعي ومستقر' : 'Normal & Stable';
  static String get statusWarning => isArabic ? 'تنبيه وملاحظة' : 'Warning & Observation';
  static String get statusCritical => isArabic ? 'حرج يستدعي تدخل فوري' : 'Critical - Immediate Attention';
  static String get statusConfirmed => isArabic ? 'مؤكد' : 'Confirmed';
  static String get statusAdmitted => isArabic ? 'تحت الرعاية المنزلية' : 'Active Home Care';
  static String get statusCancelled => isArabic ? 'ملغي' : 'Cancelled';

  // المؤشرات الحيوية الفردية (Vitals parameters)
  static String get bloodPressure => isArabic ? 'ضغط الدم' : 'Blood Pressure';
  static String get heartRate => isArabic ? 'معدل النبض' : 'Heart Rate';
  static String get temperature => isArabic ? 'درجة الحرارة' : 'Temperature';
  static String get oxygenSaturation => isArabic ? 'نسبة الأكسجين' : 'SpO2 Oxygen';
  static String get bloodSugar => isArabic ? 'مستوى السكر' : 'Blood Sugar';

  // 7. المواعيد والأطباء (Appointments & Doctors)
  static String get appointmentsTitle => isArabic ? 'سجل المواعيد والزيارات' : 'Appointments & Visits';
  static String get noAppointments => isArabic ? 'لا توجد مواعيد مسجلة حتى الآن' : 'No appointments recorded yet';
  static String get bookNewAppointment => isArabic ? 'حجز موعد كشف جديد' : 'Book New Consultation';
  static String get chooseDoctor => isArabic ? 'اختر الطبيب المعالج' : 'Choose Doctor';
  static String get consultationFee => isArabic ? 'سعر الكشف: ' : 'Consultation Fee: ';
  static String get currencySar => isArabic ? ' ريال' : ' SAR';
  static String get selectDate => isArabic ? 'تاريخ الموعد' : 'Appointment Date';
  static String get reasonForVisit => isArabic ? 'سبب الزيارة أو الشكوى' : 'Reason for Visit';
  static String get confirmBooking => isArabic ? 'تأكيد حجز الموعد' : 'Confirm Appointment';
  static String get bookingSuccess => isArabic ? 'تم حجز الموعد بنجاح!' : 'Appointment booked successfully!';
  static String get prescriptions => isArabic ? 'الروشتات والأدوية' : 'Prescriptions & Medicines';

  // 8. المظهر والمود (Theme & Appearance)
  static String get themeTitle => isArabic ? 'مظهر التطبيق' : 'App Theme';
  static String get themeLight => isArabic ? 'الوضع الفاتح' : 'Light Mode';
  static String get themeDark => isArabic ? 'الوضع الداكن' : 'Dark Mode';
  static String get themeSystem => isArabic ? 'تلقائي حسب نظام الجهاز' : 'System Default';
  static String get languageTitle => isArabic ? 'لغة التطبيق' : 'App Language';
  static String get langArabic => isArabic ? 'العربية' : 'Arabic';
  static String get langEnglish => isArabic ? 'English' : 'English';

  // 9. الأزرار العامة والتنبيهات (Common & Actions)
  static String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  static String get save => isArabic ? 'حفظ' : 'Save';
  static String get close => isArabic ? 'إغلاق' : 'Close';
  static String get ok => isArabic ? 'موافق' : 'OK';
  static String get error => isArabic ? 'حدث خطأ' : 'Error Occurred';
  static String get retry => isArabic ? 'إعادة المحاولة' : 'Retry';
  static String get loading => isArabic ? 'جاري التحميل...' : 'Loading...';
}
