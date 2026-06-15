import '../../domain/entities/prayer_times.dart';

class PrayerTimesModel extends PrayerTimes {
  const PrayerTimesModel({
    required super.fajr,
    required super.sunrise,
    required super.dhuhr,
    required super.asr,
    required super.maghrib,
    required super.isha,
    super.imsak,
    super.midnight,
  });

  factory PrayerTimesModel.fromEntity(PrayerTimes entity) {
    return PrayerTimesModel(
      fajr: entity.fajr,
      sunrise: entity.sunrise,
      dhuhr: entity.dhuhr,
      asr: entity.asr,
      maghrib: entity.maghrib,
      isha: entity.isha,
      imsak: entity.imsak,
      midnight: entity.midnight,
    );
  }

  Map<String, dynamic> toJson() => {
        'fajr': fajr.toIso8601String(),
        'sunrise': sunrise.toIso8601String(),
        'dhuhr': dhuhr.toIso8601String(),
        'asr': asr.toIso8601String(),
        'maghrib': maghrib.toIso8601String(),
        'isha': isha.toIso8601String(),
        if (imsak != null) 'imsak': imsak!.toIso8601String(),
        if (midnight != null) 'midnight': midnight!.toIso8601String(),
      };

  factory PrayerTimesModel.fromJson(Map<String, dynamic> json) =>
      PrayerTimesModel(
        fajr: DateTime.parse(json['fajr'] as String),
        sunrise: DateTime.parse(json['sunrise'] as String),
        dhuhr: DateTime.parse(json['dhuhr'] as String),
        asr: DateTime.parse(json['asr'] as String),
        maghrib: DateTime.parse(json['maghrib'] as String),
        isha: DateTime.parse(json['isha'] as String),
        imsak: json['imsak'] != null
            ? DateTime.parse(json['imsak'] as String)
            : null,
        midnight: json['midnight'] != null
            ? DateTime.parse(json['midnight'] as String)
            : null,
      );
}
