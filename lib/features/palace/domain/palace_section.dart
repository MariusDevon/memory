import 'package:memory/features/palace/domain/palace_symbol.dart';

/// A section of text within a session, mapped to one palace scene image.
///
/// Each section holds up to 12 symbols (the grid capacity). If the source
/// text contains more than 12 extractable symbols, it is split into multiple
/// sections—each backed by its own generated image.
class PalaceSection {
  const PalaceSection({
    required this.id,
    required this.title,
    required this.bodyText,
    required this.symbols,
    this.imagePrompt,
    this.imageBytes,
    this.environment,
  });

  /// Unique identifier.
  final String id;

  /// Short title for this section.
  final String title;

  /// The source text this section covers.
  final String bodyText;

  /// Symbols extracted and grid-placed for this section (max 12).
  final List<PalaceSymbol> symbols;

  /// The image generation prompt built from symbols.
  final String? imagePrompt;

  /// Raw bytes of the generated palace scene image (PNG/JPEG).
  final List<int>? imageBytes;

  /// Environment description for image generation.
  final String? environment;

  /// Serialise to JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'bodyText': bodyText,
        'symbols': symbols
            .map((PalaceSymbol s) => s.toJson())
            .toList(),
        'imagePrompt': imagePrompt,
        'environment': environment,
        // imageBytes stored separately as binary, not in JSON.
      };

  /// Deserialise from JSON map.
  factory PalaceSection.fromJson(Map<String, dynamic> json) {
    return PalaceSection(
      id: json['id'] as String,
      title: json['title'] as String,
      bodyText: json['bodyText'] as String,
      symbols: (json['symbols'] as List<dynamic>)
          .map((dynamic e) =>
              PalaceSymbol.fromJson(e as Map<String, dynamic>))
          .toList(),
      imagePrompt: json['imagePrompt'] as String?,
      environment: json['environment'] as String?,
    );
  }

  /// Create a copy with updated fields.
  PalaceSection copyWith({
    String? title,
    String? bodyText,
    List<PalaceSymbol>? symbols,
    String? imagePrompt,
    List<int>? imageBytes,
    String? environment,
  }) {
    return PalaceSection(
      id: id,
      title: title ?? this.title,
      bodyText: bodyText ?? this.bodyText,
      symbols: symbols ?? this.symbols,
      imagePrompt: imagePrompt ?? this.imagePrompt,
      imageBytes: imageBytes ?? this.imageBytes,
      environment: environment ?? this.environment,
    );
  }
}
