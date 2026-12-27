import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/features/dashboard/presentation/cubit/dashboard_cubit.dart';

void main() {
  late DashboardCubit cubit;

  setUp(() {
    cubit = DashboardCubit();
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state should have selectedIndex 0', () {
    expect(cubit.state.selectedIndex, equals(0));
  });

  test('selectTab should update selectedIndex cleanly', () {
    cubit.selectTab(2);
    expect(cubit.state.selectedIndex, equals(2));

    cubit.selectTab(4);
    expect(cubit.state.selectedIndex, equals(4));
  });
}
