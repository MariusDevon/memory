/// Heuristic text splitter that divides content into chunks suitable for
/// memory palace scene generation.
///
/// The splitter estimates "symbol density" — how many distinct concepts a
/// text chunk likely contains. Each scene image can hold up to 12 symbols,
/// so chunks are sized to produce roughly 8–12 symbols each.
class TextSplitter {
  TextSplitter._();

  /// Maximum symbols per scene image.
  static const int maxSymbolsPerImage = 12;

  /// Target concepts per chunk (aim below max to leave room for depth layers).
  static const int _targetConceptsPerChunk = 10;

  /// Approximate words per concept heuristic.
  static const int _wordsPerConcept = 40;

  /// Split [text] into chunks, each expected to produce ≤12 symbols.
  ///
  /// Strategy:
  /// 1. Split by double newlines (paragraphs).
  /// 2. Detect headings (short lines followed by longer text).
  /// 3. Score each paragraph for concept density.
  /// 4. Group paragraphs into chunks that stay under the symbol budget.
  static List<TextChunk> split(String text) {
    final List<String> paragraphs = _splitParagraphs(text);
    if (paragraphs.isEmpty) {
      return <TextChunk>[
        TextChunk(text: text, estimatedSymbols: 1, title: 'Content'),
      ];
    }

    final List<_ScoredParagraph> scored = <_ScoredParagraph>[];
    for (final String para in paragraphs) {
      scored.add(_ScoredParagraph(
        text: para,
        conceptScore: _estimateConceptCount(para),
      ));
    }

    // Group paragraphs into chunks, respecting symbol budget.
    final List<TextChunk> chunks = <TextChunk>[];
    List<_ScoredParagraph> currentGroup = <_ScoredParagraph>[];
    int currentScore = 0;

    for (final _ScoredParagraph para in scored) {
      // If adding this paragraph would exceed budget, flush current group.
      if (currentGroup.isNotEmpty &&
          currentScore + para.conceptScore > _targetConceptsPerChunk) {
        chunks.add(_buildChunk(currentGroup, chunks.length + 1));
        currentGroup = <_ScoredParagraph>[];
        currentScore = 0;
      }

      currentGroup.add(para);
      currentScore += para.conceptScore;

      // If a single paragraph exceeds the budget on its own, flush it.
      if (currentScore >= _targetConceptsPerChunk) {
        chunks.add(_buildChunk(currentGroup, chunks.length + 1));
        currentGroup = <_ScoredParagraph>[];
        currentScore = 0;
      }
    }

    // Flush remaining.
    if (currentGroup.isNotEmpty) {
      // If only one chunk total and this is a small remainder, merge.
      if (chunks.isNotEmpty && currentScore <= 3) {
        final TextChunk last = chunks.removeLast();
        final String merged =
            '${last.text}\n\n${currentGroup.map((_ScoredParagraph p) => p.text).join('\n\n')}';
        chunks.add(TextChunk(
          text: merged,
          estimatedSymbols: last.estimatedSymbols + currentScore,
          title: last.title,
        ));
      } else {
        chunks.add(_buildChunk(currentGroup, chunks.length + 1));
      }
    }

    // Ensure at least one chunk.
    if (chunks.isEmpty) {
      chunks.add(TextChunk(text: text, estimatedSymbols: 1, title: 'Content'));
    }

    return chunks;
  }

  /// Split text into paragraphs (double-newline separated).
  static List<String> _splitParagraphs(String text) {
    return text
        .split(RegExp(r'\n\s*\n'))
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .toList();
  }

  /// Estimate how many distinct concepts a paragraph contains.
  static int _estimateConceptCount(String text) {
    final int wordCount = text.split(RegExp(r'\s+')).length;

    // Short lines (headings, titles) = low concept density.
    if (wordCount < 8) return 1;

    // Count bullet points / list items as separate concepts.
    final int bulletCount =
        RegExp(r'(?:^|\n)\s*[\-\•\*\d]+[\.\)]\s').allMatches(text).length;

    // Base concept count from word density.
    int concepts = (wordCount / _wordsPerConcept).ceil();

    // Add bullet items as bonus concepts.
    concepts += bulletCount;

    return concepts.clamp(1, maxSymbolsPerImage);
  }

  /// Build a [TextChunk] from a group of scored paragraphs.
  static TextChunk _buildChunk(
    List<_ScoredParagraph> group,
    int chunkNumber,
  ) {
    final String combined =
        group.map((_ScoredParagraph p) => p.text).join('\n\n');
    final int totalScore = group.fold(
      0,
      (int sum, _ScoredParagraph p) => sum + p.conceptScore,
    );

    // Try to extract a title from the first line if it looks like a heading.
    String title = 'Section $chunkNumber';
    final String firstLine = group.first.text.split('\n').first.trim();
    if (firstLine.length <= 80 && !firstLine.endsWith('.')) {
      title = firstLine;
    }

    return TextChunk(
      text: combined,
      estimatedSymbols: totalScore.clamp(1, maxSymbolsPerImage),
      title: title,
    );
  }
}

/// A chunk of text ready for symbol extraction and image generation.
class TextChunk {
  const TextChunk({
    required this.text,
    required this.estimatedSymbols,
    required this.title,
  });

  /// The text content for this chunk.
  final String text;

  /// Estimated number of symbols this chunk will produce.
  final int estimatedSymbols;

  /// A short title derived from the chunk content.
  final String title;
}

class _ScoredParagraph {
  const _ScoredParagraph({required this.text, required this.conceptScore});

  final String text;
  final int conceptScore;
}
