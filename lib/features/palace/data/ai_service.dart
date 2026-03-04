import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:memory/features/palace/domain/grid_sector.dart';
import 'package:memory/features/palace/domain/palace_symbol.dart';
import 'package:memory/features/palace/domain/symbol_size.dart';

/// Result of symbol extraction from text.
class SymbolExtractionResult {
  const SymbolExtractionResult({
    required this.symbols,
    required this.environment,
    required this.title,
  });

  final List<PalaceSymbol> symbols;
  final String environment;
  final String title;
}

/// Abstract AI service interface — swap implementations freely.
abstract class AiService {
  /// Extract symbols from text, assigning grid sectors.
  /// Returns up to 12 symbols per call (one image worth).
  Future<SymbolExtractionResult> extractSymbols(String text);

  /// Generate a palace scene image from an image prompt.
  /// Returns raw image bytes (PNG/JPEG).
  Future<List<int>> generateImage(String prompt);
}

/// Gemini API implementation of [AiService].
///
/// Uses Gemini for both text analysis (symbol extraction) and image generation.
class GeminiService implements AiService {
  GeminiService({required this.apiKey});

  final String apiKey;

  static const String _textModel = 'gemini-2.0-flash';
  static const String _imageModel = 'gemini-2.0-flash-preview-image-generation';

  String get _textEndpoint =>
      'https://generativelanguage.googleapis.com/v1beta/models/$_textModel:generateContent?key=$apiKey';

  String get _imageEndpoint =>
      'https://generativelanguage.googleapis.com/v1beta/models/$_imageModel:generateContent?key=$apiKey';

  @override
  Future<SymbolExtractionResult> extractSymbols(String text) async {
    final String prompt = _buildExtractionPrompt(text);

    final http.Response response = await http.post(
      Uri.parse(_textEndpoint),
      headers: <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(<String, dynamic>{
        'contents': <Map<String, dynamic>>[
          <String, dynamic>{
            'parts': <Map<String, String>>[
              <String, String>{'text': prompt},
            ],
          },
        ],
        'generationConfig': <String, dynamic>{
          'temperature': 0.3,
          'responseMimeType': 'application/json',
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini symbol extraction failed (${response.statusCode}): '
        '${response.body}',
      );
    }

    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;
    final String rawJson = _extractText(body);
    return _parseExtractionResponse(rawJson);
  }

  @override
  Future<List<int>> generateImage(String prompt) async {
    final http.Response response = await http.post(
      Uri.parse(_imageEndpoint),
      headers: <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(<String, dynamic>{
        'contents': <Map<String, dynamic>>[
          <String, dynamic>{
            'parts': <Map<String, String>>[
              <String, String>{'text': prompt},
            ],
          },
        ],
        'generationConfig': <String, dynamic>{
          'responseModalities': <String>['TEXT', 'IMAGE'],
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini image generation failed (${response.statusCode}): '
        '${response.body}',
      );
    }

    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;
    return _extractImageBytes(body);
  }

  /// Build the symbol extraction prompt.
  String _buildExtractionPrompt(String text) {
    final StringBuffer sb = StringBuffer()
      ..writeln('You are a memory palace designer.')
      ..writeln()
      ..writeln('Analyze the following text and extract key concepts.')
      ..writeln('Map each concept to a symbolic visual object and assign it')
      ..writeln('to a position on the 12-sector memory palace grid.')
      ..writeln()
      ..writeln('The 12 sectors are:')
      ..writeln('Spatial 3x3: CENTER (core concept, dominant),')
      ..writeln('  NORTH, NORTH-EAST, EAST, SOUTH-EAST, SOUTH,')
      ..writeln('  SOUTH-WEST, WEST, NORTH-WEST')
      ..writeln('Depth layers: FOREGROUND, MIDGROUND, BACKGROUND')
      ..writeln()
      ..writeln('Rules:')
      ..writeln('- Extract up to 12 symbols maximum')
      ..writeln('- Exactly 1 symbol must be "dominant" (CENTER)')
      ..writeln('- 3-5 symbols should be "primary"')
      ..writeln('- Remaining symbols are "secondary"')
      ..writeln('- Each sector used at most once')
      ..writeln('- CENTER = most important concept')
      ..writeln('- NORTH = diplomacy/institutions')
      ..writeln('- EAST = economic/resources')
      ..writeln('- WEST = action/tactical')
      ..writeln('- SOUTH = outcome/aftermath')
      ..writeln()
      ..writeln('Respond with valid JSON in this exact format:')
      ..writeln('{')
      ..writeln('  "title": "Short descriptive title",')
      ..writeln('  "environment": "one-line scene description",')
      ..writeln('  "symbols": [')
      ..writeln('    {')
      ..writeln('      "concept": "what this represents",')
      ..writeln('      "symbolDescription": "visual description of the object",')
      ..writeln('      "sector": "CENTER",')
      ..writeln('      "size": "dominant"')
      ..writeln('    }')
      ..writeln('  ]')
      ..writeln('}')
      ..writeln()
      ..writeln('Valid sector values: CENTER, NORTH, NORTH-EAST, EAST,')
      ..writeln('SOUTH-EAST, SOUTH, SOUTH-WEST, WEST, NORTH-WEST,')
      ..writeln('FOREGROUND, MIDGROUND, BACKGROUND')
      ..writeln()
      ..writeln('Valid size values: dominant, primary, secondary')
      ..writeln()
      ..writeln('TEXT TO ANALYZE:')
      ..writeln(text);
    return sb.toString();
  }

  /// Extract text content from Gemini response.
  String _extractText(Map<String, dynamic> body) {
    final List<dynamic> candidates =
        body['candidates'] as List<dynamic>? ?? <dynamic>[];
    if (candidates.isEmpty) throw Exception('No candidates in Gemini response');
    final Map<String, dynamic> candidate =
        candidates.first as Map<String, dynamic>;
    final Map<String, dynamic> content =
        candidate['content'] as Map<String, dynamic>;
    final List<dynamic> parts = content['parts'] as List<dynamic>;
    for (final dynamic part in parts) {
      final Map<String, dynamic> partMap = part as Map<String, dynamic>;
      if (partMap.containsKey('text')) {
        return partMap['text'] as String;
      }
    }
    throw Exception('No text part in Gemini response');
  }

  /// Extract image bytes from Gemini response.
  List<int> _extractImageBytes(Map<String, dynamic> body) {
    final List<dynamic> candidates =
        body['candidates'] as List<dynamic>? ?? <dynamic>[];
    if (candidates.isEmpty) throw Exception('No candidates in Gemini response');
    final Map<String, dynamic> candidate =
        candidates.first as Map<String, dynamic>;
    final Map<String, dynamic> content =
        candidate['content'] as Map<String, dynamic>;
    final List<dynamic> parts = content['parts'] as List<dynamic>;
    for (final dynamic part in parts) {
      final Map<String, dynamic> partMap = part as Map<String, dynamic>;
      if (partMap.containsKey('inlineData')) {
        final Map<String, dynamic> inlineData =
            partMap['inlineData'] as Map<String, dynamic>;
        final String b64 = inlineData['data'] as String;
        return base64Decode(b64);
      }
    }
    throw Exception('No image data in Gemini response');
  }

  /// Parse the JSON extraction response into a [SymbolExtractionResult].
  SymbolExtractionResult _parseExtractionResponse(String rawJson) {
    final Map<String, dynamic> data =
        jsonDecode(rawJson) as Map<String, dynamic>;
    final String title = data['title'] as String? ?? 'Untitled';
    final String environment =
        data['environment'] as String? ?? 'a symbolic landscape';
    final List<dynamic> symbolList =
        data['symbols'] as List<dynamic>? ?? <dynamic>[];

    final Map<String, GridSector> sectorLookup = <String, GridSector>{};
    for (final GridSector s in GridSector.values) {
      sectorLookup[s.label] = s;
      sectorLookup[s.name] = s;
    }

    final Map<String, SymbolSize> sizeLookup = <String, SymbolSize>{
      'dominant': SymbolSize.dominant,
      'primary': SymbolSize.primary,
      'secondary': SymbolSize.secondary,
    };

    final List<PalaceSymbol> symbols = <PalaceSymbol>[];
    for (final dynamic item in symbolList) {
      final Map<String, dynamic> sym = item as Map<String, dynamic>;
      final GridSector? sector = sectorLookup[sym['sector'] as String? ?? ''];
      final SymbolSize size =
          sizeLookup[sym['size'] as String? ?? ''] ?? SymbolSize.secondary;
      if (sector == null) continue;
      symbols.add(PalaceSymbol(
        concept: sym['concept'] as String? ?? '',
        symbolDescription: sym['symbolDescription'] as String? ?? '',
        sector: sector,
        size: size,
      ));
    }

    return SymbolExtractionResult(
      symbols: symbols,
      environment: environment,
      title: title,
    );
  }
}
