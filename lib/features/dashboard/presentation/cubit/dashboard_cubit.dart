import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardState {
  final int selectedIndex;

  const DashboardState({this.selectedIndex = 0});

  DashboardState copyWith({int? selectedIndex}) {
    return DashboardState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(const DashboardState(selectedIndex: 0));

  void selectTab(int index) {
    emit(state.copyWith(selectedIndex: index));
  }
}
