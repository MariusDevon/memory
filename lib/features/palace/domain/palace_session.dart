import 'package:memory/features/palace/domain/palace_section.dart';

/// The processing status of a session.
enum SessionStatus {
  /// Text pasted but not yet processed.
  pending,

  /// AI is extracting symbols and generating images.
  processing,

  /// All sections have been generated successfully.
  complete,

  /// An error occurred during processing.
  error,
}

/// A complete memory palace session.
///
/// Created when a user pastes text. Contains one or more [PalaceSection]s,
/// each backed by a generated scene image holding up to 12 symbols.
class PalaceSession {
  PalaceSession({
    required this.id,
    required this.rawText,
    required this.createdAt,
    this.title,
    this.sections = const <PalaceSection>[],
    this.status = SessionStatus.pending,
    this.errorMessage,
  });

  /// Unique identifier (UUID-like).
  final String id;

  /// The original pasted text.
  final String rawText;

  /// Human-readable session title (auto-generated from first line or AI).
  final String? title;

  /// When the session was created.
  final DateTime createdAt;

  /// Generated palace sections, each mapping to one scene image.
  final List<PalaceSection> sections;

  /// Current processing status.
  final SessionStatus status;

  /// Error message when status == error.
  final String? errorMessage;

  /// Display title: explicit title, or first 60 chars of rawText.
  String get displayTitle {
    if (title != null && title!.isNotEmpty) return title!;
    final String firstLine = rawText.split('\n').first.trim();
    if (firstLine.length <= 60) return firstLine;
    return '${firstLine.substring(0, 57)}...';
  }

  /// Serialise to JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'rawText': rawText,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'sections': sections
            .map((PalaceSection s) => s.toJson())
            .toList(),
        'status': status.name,
        'errorMessage': errorMessage,
      };

  /// Deserialise from JSON map.
  factory PalaceSession.fromJson(Map<String, dynamic> json) {
    return PalaceSession(
      id: json['id'] as String,
      rawText: json['rawText'] as String,
      title: json['title'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      sections: (json['sections'] as List<dynamic>)
          .map((dynamic e) =>
              PalaceSection.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: SessionStatus.values.firstWhere(
        (SessionStatus s) => s.name == json['status'],
        orElse: () => SessionStatus.pending,
      ),
      errorMessage: json['errorMessage'] as String?,
    );
  }

  /// Create a copy with updated fields.
  PalaceSession copyWith({
    String? title,
    List<PalaceSection>? sections,
    SessionStatus? status,
    String? errorMessage,
  }) {
    return PalaceSession(
      id: id,
      rawText: rawText,
      title: title ?? this.title,
      createdAt: createdAt,
      sections: sections ?? this.sections,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
