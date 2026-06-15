import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/location_helper.dart';
import '../../../domain/entities/location_data.dart';
import '../../../domain/usecases/get_prayer_times.dart';
import 'prayer_times_event.dart';
import 'prayer_times_state.dart';

class PrayerTimesBloc extends Bloc<PrayerTimesEvent, PrayerTimesState> {
  final GetPrayerTimes getPrayerTimes;
  final LocationHelper locationHelper;
  Timer? _countdownTimer;

  PrayerTimesBloc({
    required this.getPrayerTimes,
    required this.locationHelper,
  }) : super(const PrayerTimesState()) {
    on<FetchPrayerTimes>(_onFetchPrayerTimes);
    on<UpdateCalculationMethod>(_onUpdateMethod);
    on<RefreshPrayerTimes>(_onRefresh);
  }

  Future<void> _onFetchPrayerTimes(
    FetchPrayerTimes event,
    Emitter<PrayerTimesState> emit,
  ) async {
    emit(state.copyWith(
      status: PrayerTimesStatus.loading,
      calculationMethod: event.calculationMethod,
    ));

    try {
      final location = LocationData(
        latitude: event.latitude,
        longitude: event.longitude,
      );

      final result = getPrayerTimes(
        location: location,
        calculationMethod: event.calculationMethod,
      );

      result.fold(
        (failure) => emit(state.copyWith(
          status: PrayerTimesStatus.error,
          errorMessage: failure.message,
        )),
        (times) {
          emit(state.copyWith(
            status: PrayerTimesStatus.loaded,
            prayerTimes: times,
            location: location,
            timeToNextPrayer: times.timeToNextPrayer,
            nextPrayerName: times.nextPrayerName,
          ));
          _startCountdown();
        },
      );
    } catch (e) {
      emit(state.copyWith(
        status: PrayerTimesStatus.error,
        errorMessage: 'Unexpected error: ${e.toString()}',
      ));
    }
  }

  void _onUpdateMethod(
    UpdateCalculationMethod event,
    Emitter<PrayerTimesState> emit,
  ) {
    emit(state.copyWith(calculationMethod: event.methodId));
    // Re-fetch with new method
    if (state.location != null) {
      add(FetchPrayerTimes(
        latitude: state.location!.latitude,
        longitude: state.location!.longitude,
        calculationMethod: event.methodId,
      ));
    }
  }

  void _onRefresh(
    RefreshPrayerTimes event,
    Emitter<PrayerTimesState> emit,
  ) {
    if (state.location != null) {
      add(FetchPrayerTimes(
        latitude: state.location!.latitude,
        longitude: state.location!.longitude,
        calculationMethod: state.calculationMethod,
      ));
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.prayerTimes != null && !isClosed) {
        emit(state.copyWith(
          timeToNextPrayer: state.prayerTimes!.timeToNextPrayer,
          nextPrayerName: state.prayerTimes!.nextPrayerName,
        ));

        // Auto-refresh at prayer time boundary
        if (state.timeToNextPrayer != null &&
            state.timeToNextPrayer!.inSeconds <= 0) {
          add(RefreshPrayerTimes());
        }
      }
    });
  }

  @override
  Future<void> close() {
    _countdownTimer?.cancel();
    return super.close();
  }
}
