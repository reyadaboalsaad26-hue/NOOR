import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

enum AppTab { prayer, quran, qibla, athkar, more }

class NavigationState extends Equatable {
  final AppTab currentTab;
  final int tabIndex;

  const NavigationState({
    this.currentTab = AppTab.prayer,
    this.tabIndex = 0,
  });

  NavigationState copyWith({AppTab? currentTab, int? tabIndex}) {
    return NavigationState(
      currentTab: currentTab ?? this.currentTab,
      tabIndex: tabIndex ?? this.tabIndex,
    );
  }

  @override
  List<Object?> get props => [currentTab, tabIndex];
}

class NavigationBloc extends Bloc<NavigationEvent, NavigationState> {
  NavigationBloc() : super(const NavigationState()) {
    on<NavigateToTab>(_onNavigate);
  }

  void _onNavigate(NavigateToTab event, Emitter<NavigationState> emit) {
    emit(state.copyWith(
      currentTab: event.tab,
      tabIndex: event.tab.index,
    ));
  }
}

abstract class NavigationEvent extends Equatable {
  const NavigationEvent();
  @override
  List<Object?> get props => [];
}

class NavigateToTab extends NavigationEvent {
  final AppTab tab;
  const NavigateToTab({required this.tab});
  @override
  List<Object?> get props => [tab];
}
