import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../../care_packages/presentation/views/care_packages_screen.dart';
import '../../../home_lab/presentation/views/home_lab_screen.dart';
import '../../../invoices/presentation/views/invoices_screen.dart';

/// تبويب «رعايتي» — 3 تبويبات داخلية حقيقية مربوطة 100% بخدمات Odoo 19 (:8079)
/// (باقات الرعاية · المختبر المنزلي · الفواتير)
class MyHealthTabView extends StatelessWidget {
  final PatientEntity patient;

  const MyHealthTabView({
    super.key,
    required this.patient,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.getPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.getSurface(context),
              border: Border(
                bottom: BorderSide(color: AppColors.getBorder(context)),
              ),
            ),
            child: TabBar(
              isScrollable: false,
              indicatorColor: primary,
              indicatorWeight: 2.5,
              labelColor: primary,
              unselectedLabelColor: secondary,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              tabs: [
                Tab(text: AppStrings.tr('الباقات', 'Packages')),
                Tab(text: AppStrings.tr('المختبر', 'Home Lab')),
                Tab(text: AppStrings.tr('الفواتير', 'Invoices')),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                CarePackagesScreen(
                  patientId: patient.id,
                  patientName: patient.name,
                  patientMrn: patient.mrn,
                  patientPhone: patient.phone,
                ),
                HomeLabScreen(
                  patientId: patient.id,
                  patientName: patient.name,
                  patientMrn: patient.mrn,
                  patientPhone: patient.phone,
                ),
                InvoicesScreen(
                  patientId: patient.id,
                  patientName: patient.name,
                  patientMrn: patient.mrn,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
