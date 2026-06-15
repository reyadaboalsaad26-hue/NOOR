import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' as perm;

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/prayer_times.dart';

enum SilentModeStatus { inactive, activeAtMosque, activeDuringPrayer }

class SilentModeState extends Equatable {
  final SilentModeStatus status;
  final bool enabled;
  final double? mosqueLatitude;
  final double? mosqueLongitude;
  final String? mosqueName;
  final bool isMonitoring;

  const SilentModeState({
    this.status = SilentModeStatus.inactive,
    this.enabled = false,
    this.mosqueLatitude,
    this.mosqueLongitude,
    this.mosqueName,
    this.isMonitoring = false,
  });

  SilentModeState copyWith({
    SilentModeStatus? status,
    bool? enabled,
    double? mosqueLatitude,
    double? mosqueLongitude,
    String? mosqueName,
    bool? isMonitoring,
  }) {
    return SilentModeState(
      status: status ?? this.status,
      enabled: enabled ?? this.enabled,
      mosqueLatitude: mosqueLatitude ?? this.mosqueLatitude,
      mosqueLongitude: mosqueLongitude ?? this.mosqueLongitude,
      mosqueName: mosqueName ?? this.mosqueName,
      isMonitoring: isMonitoring ?? this.isMonitoring,
    );
  }

  @override
  List<Object?> get props =>
      [status, enabled, mosqueLatitude, mosqueLongitude, mosqueName];
}

class SilentModeBloc extends Bloc<SilentModeEvent, SilentModeState> {
  StreamSubscription<Position>? _positionSubscription;
  Timer? _silentTimer;

  SilentModeBloc() : super(const SilentModeState()) {
    on<EnableSilentMode>(_onEnable);
    on<DisableSilentMode>(_onDisable);
    on<SetMosqueLocation>(_onSetMosque);
    on<PrayerTimeStarted>(_onPrayerTime);
    on<RestoreSoundProfile>(_onRestore);
    on<SetSilentModeStatus>(_onSetStatus);
  }

  void _onSetStatus(SetSilentModeStatus event, Emitter<SilentModeState> emit) {
    emit(state.copyWith(status: event.status));
  }

  Future<void> _onEnable(
    EnableSilentMode event,
    Emitter<SilentModeState> emit,
  ) async {
    final granted = await perm.Permission.locationAlways.request();
    if (!granted.isGranted) return;

    emit(state.copyWith(enabled: true, isMonitoring: true));
    _startProximityMonitoring();
  }

  void _onDisable(
    DisableSilentMode event,
    Emitter<SilentModeState> emit,
  ) {
    _positionSubscription?.cancel();
    _silentTimer?.cancel();
    _restoreRinger();
    emit(const SilentModeState());
  }

  void _onSetMosque(
    SetMosqueLocation event,
    Emitter<SilentModeState> emit,
  ) {
    emit(state.copyWith(
      mosqueLatitude: event.latitude,
      mosqueLongitude: event.longitude,
      mosqueName: event.name,
    ));
  }

  void _onPrayerTime(
    PrayerTimeStarted event,
    Emitter<SilentModeState> emit,
  ) {
    _activateSilentMode(SilentModeStatus.activeDuringPrayer);
    emit(state.copyWith(status: SilentModeStatus.activeDuringPrayer));
  }

  void _onRestore(
    RestoreSoundProfile event,
    Emitter<SilentModeState> emit,
  ) {
    _restoreRinger();
    emit(state.copyWith(status: SilentModeStatus.inactive));
  }

  void _startProximityMonitoring() {
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 50,
      ),
    ).listen((Position pos) {
      if (state.mosqueLatitude == null || state.mosqueLongitude == null) return;

      final distance = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        state.mosqueLatitude!,
        state.mosqueLongitude!,
      );

      if (distance <= AppConstants.mosqueProximityKm * 1000 &&
          state.status == SilentModeStatus.inactive) {
        _activateSilentMode(SilentModeStatus.activeAtMosque);
        add(SetSilentModeStatus(SilentModeStatus.activeAtMosque));
      } else if (distance > AppConstants.mosqueProximityKm * 1000 &&
          state.status == SilentModeStatus.activeAtMosque) {
        _restoreRinger();
        add(SetSilentModeStatus(SilentModeStatus.inactive));
      }
    });
  }

  void _activateSilentMode(SilentModeStatus status) {
    SystemChannels.platform.invokeMethod('SystemSoundMode.set', 'silent');
    HapticFeedback.mediumImpact();

    _silentTimer?.cancel();
    _silentTimer = Timer(
      Duration(minutes: AppConstants.silentModeDurationMinutes),
      () {
        _restoreRinger();
        add(SetSilentModeStatus(SilentModeStatus.inactive));
      },
    );
  }

  void _restoreRinger() {
    SystemChannels.platform.invokeMethod('SystemSoundMode.set', 'normal');
    _silentTimer?.cancel();
  }

  @override
  Future<void> close() {
    _positionSubscription?.cancel();
    _silentTimer?.cancel();
    return super.close();
  }
}

// Events
abstract class SilentModeEvent extends Equatable {
  const SilentModeEvent();
  @override
  List<Object?> get props => [];
}

class EnableSilentMode extends SilentModeEvent {}
class DisableSilentMode extends SilentModeEvent {}
class RestoreSoundProfile extends SilentModeEvent {}

class SetMosqueLocation extends SilentModeEvent {
  final double latitude;
  final double longitude;
  final String? name;

  const SetMosqueLocation({
    required this.latitude,
    required this.longitude,
    this.name,
  });

  @override
  List<Object?> get props => [latitude, longitude, name];
}

class PrayerTimeStarted extends SilentModeEvent {}

class SetSilentModeStatus extends SilentModeEvent {
  final SilentModeStatus status;
  const SetSilentModeStatus(this.status);
  @override
  List<Object?> get props => [status];
}
