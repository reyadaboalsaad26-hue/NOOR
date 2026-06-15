import 'package:equatable/equatable.dart';

enum AthkarCategory { morning, evening, postPrayer, general, sleep }

class AthkarItem extends Equatable {
  final String id;
  final String arabicText;
  final String? translation;
  final String? transliteration;
  final String? reference;
  final int? repeatCount;
  final AthkarCategory category;
  final String? audioUrl;

  const AthkarItem({
    required this.id,
    required this.arabicText,
    this.translation,
    this.transliteration,
    this.reference,
    this.repeatCount,
    required this.category,
    this.audioUrl,
  });

  AthkarItem copyWith({int? completedCount}) {
    return AthkarItem(
      id: id,
      arabicText: arabicText,
      translation: translation,
      transliteration: transliteration,
      reference: reference,
      repeatCount: repeatCount,
      category: category,
      audioUrl: audioUrl,
    );
  }

  @override
  List<Object?> get props =>
      [id, arabicText, translation, category, repeatCount];
}
