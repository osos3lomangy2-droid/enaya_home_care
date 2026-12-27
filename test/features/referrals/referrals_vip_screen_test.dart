import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/referrals/domain/entities/referral_profile_entity.dart';
import 'package:enaya_home_care/features/referrals/domain/repositories/referrals_repository.dart';
import 'package:enaya_home_care/features/referrals/presentation/cubit/referrals_cubit.dart';
import 'package:enaya_home_care/features/referrals/presentation/views/referrals_vip_screen.dart';

class FakeReferralsRepository implements ReferralsRepository {
  String? appliedCode;

  @override
  Future<Either<Failure, ReferralProfileEntity>> getPatientReferralProfile(
    int patientId,
  ) async {
    return const Right(
      ReferralProfileEntity(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        referralCode: 'REF-8421',
        shareLink: 'https://wa.me/?text=REF-8421',
        successfulReferralsCount: 2,
        isVip: true,
        walletBalance: 200.0,
        referrals: [
          ReferralRecordItem(
            id: 1,
            name: 'REF/2026/0001',
            state: 'rewarded',
            rewardAmount: 100.0,
            discountAmount: 100.0,
          ),
        ],
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> applyReferralCode({
    required String referralCode,
    required String phone,
    String patientName = '',
  }) async {
    appliedCode = referralCode;
    return const Right({
      'ok': true,
      'discount_amount': 100.0,
      'message': 'تم تفعيل كود الإحالة بنجاح وحصلت على خصم 100 ر.س.',
    });
  }
}

void main() {
  testWidgets('ReferralsVipScreen displays REF code, VIP badge, stats and applies code',
      (tester) async {
    final repo = FakeReferralsRepository();
    final cubit = ReferralsCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: ReferralsVipScreen(
          patientId: 101,
          patientPhone: '0551234567',
          cubitOverride: cubit,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('referral_code_text')), findsOneWidget);
    expect(find.text('REF-8421'), findsOneWidget);
    expect(find.byKey(const Key('vip_badge')), findsOneWidget);
    expect(find.text('200 ر.س'), findsOneWidget);
    expect(find.text('REF/2026/0001'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('apply_referral_code_field')),
      'REF-9999',
    );
    await tester.tap(find.byKey(const Key('apply_referral_code_button')));
    await tester.pumpAndSettle();

    expect(repo.appliedCode, 'REF-9999');
    expect(find.textContaining('خصم 100 ر.س'), findsOneWidget);
  });
}
