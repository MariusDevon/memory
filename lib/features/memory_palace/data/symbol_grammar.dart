/// Universal symbol grammar for memory palace scenes.
///
/// Instead of inventing symbols each time, the system uses a consistent
/// symbolic language. Each key maps to a universal meaning, allowing the
/// system to work across all subjects (law, history, medicine, engineering).
class SymbolGrammar {
  SymbolGrammar._();

  /// Core symbol mappings: key -> (meaning, default visual description).
  static const Map<String, ({String meaning, String visual})> symbols =
      <String, ({String meaning, String visual})>{
    // === Access & Control ===
    'key': (meaning: 'Access or breakthrough', visual: 'A golden key'),
    'chain': (meaning: 'Restriction or binding', visual: 'Heavy iron chains'),
    'lock': (meaning: 'Security or barrier', visual: 'A massive padlock'),
    'gate': (meaning: 'Threshold or entry', visual: 'An ornate gateway'),

    // === Law & Governance ===
    'scroll': (meaning: 'Law or decree', visual: 'An ancient scroll'),
    'gavel': (meaning: 'Judicial authority', visual: 'A wooden gavel'),
    'scales': (
      meaning: 'Justice or balance',
      visual: 'Golden scales of justice'
    ),
    'crown': (meaning: 'Sovereignty or rule', visual: 'A jewelled crown'),
    'throne': (meaning: 'Power or authority', visual: 'A stone throne'),
    'seal': (meaning: 'Official sanction', visual: 'A wax seal stamp'),

    // === Boundaries & Territory ===
    'wall': (meaning: 'Border or division', visual: 'A massive stone wall'),
    'bridge': (
      meaning: 'Connection or alliance',
      visual: 'A grand stone bridge'
    ),
    'flag': (meaning: 'National identity', visual: 'A waving banner'),
    'map': (meaning: 'Territory or domain', visual: 'An unrolled map'),

    // === Conflict & Force ===
    'sword': (meaning: 'Military action', visual: 'A gleaming sword'),
    'shield': (meaning: 'Defence or protection', visual: 'A battle shield'),
    'cannon': (
      meaning: 'Artillery or bombardment',
      visual: 'A bronze cannon'
    ),
    'tank': (meaning: 'Armoured assault', visual: 'A heavy battle tank'),
    'missile': (
      meaning: 'Strategic strike',
      visual: 'A ballistic missile on a launcher'
    ),
    'trench': (meaning: 'Entrenchment or siege', visual: 'A deep trench'),
    'skull': (
      meaning: 'Death or casualties',
      visual: 'A weathered human skull'
    ),

    // === Diplomacy & Cooperation ===
    'dove': (meaning: 'Peace or ceasefire', visual: 'A white dove in flight'),
    'handshake': (
      meaning: 'Treaty or agreement',
      visual: 'Two hands clasping'
    ),
    'olive_branch': (
      meaning: 'Peace offering',
      visual: 'A green olive branch'
    ),
    'round_table': (
      meaning: 'Multilateral negotiation',
      visual: 'A large round table'
    ),

    // === Economy & Resources ===
    'coin': (meaning: 'Currency or wealth', visual: 'A stack of gold coins'),
    'barrel': (meaning: 'Oil or fuel', visual: 'An oil barrel'),
    'gear': (meaning: 'Industry or mechanism', visual: 'A large iron gear'),
    'ship': (meaning: 'Trade or naval power', visual: 'A cargo vessel'),
    'pipeline': (
      meaning: 'Resource transport',
      visual: 'An industrial pipeline'
    ),
    'market': (
      meaning: 'Commerce or exchange',
      visual: 'A market stall with goods'
    ),

    // === Knowledge & Ideas ===
    'torch': (
      meaning: 'Ideology or enlightenment',
      visual: 'A blazing torch'
    ),
    'book': (meaning: 'Knowledge or doctrine', visual: 'A massive open book'),
    'compass': (
      meaning: 'Navigation or direction',
      visual: 'A golden compass'
    ),
    'lens': (
      meaning: 'Discovery or investigation',
      visual: 'A magnifying lens'
    ),
    'telescope': (
      meaning: 'Vision or foresight',
      visual: 'A brass telescope'
    ),

    // === Technology & Science ===
    'circuit': (
      meaning: 'Digital technology',
      visual: 'A glowing circuit board'
    ),
    'atom': (meaning: 'Nuclear or atomic', visual: 'An orbiting atom model'),
    'helix': (meaning: 'Genetics or biology', visual: 'A DNA double helix'),
    'reactor': (
      meaning: 'Energy or nuclear power',
      visual: 'A reactor core'
    ),
    'satellite': (
      meaning: 'Communication or surveillance',
      visual: 'An orbiting satellite'
    ),
    'rocket': (
      meaning: 'Exploration or launch',
      visual: 'A rocket on a launchpad'
    ),

    // === Infrastructure ===
    'tower': (meaning: 'Strength or landmark', visual: 'A stone tower'),
    'dome': (
      meaning: 'Government or institution',
      visual: 'A domed parliament building'
    ),
    'factory': (
      meaning: 'Production or manufacturing',
      visual: 'A smokestack factory'
    ),
    'dam': (meaning: 'Control or blockage', visual: 'A massive concrete dam'),
    'railroad': (
      meaning: 'Transport or connection',
      visual: 'Railroad tracks converging'
    ),

    // === Nature & Environment ===
    'tree': (meaning: 'Growth or roots', visual: 'A towering ancient tree'),
    'river': (meaning: 'Flow or boundary', visual: 'A winding river'),
    'mountain': (
      meaning: 'Obstacle or achievement',
      visual: 'A snow-capped mountain'
    ),
    'storm': (meaning: 'Crisis or upheaval', visual: 'Dark storm clouds'),
    'fire': (
      meaning: 'Destruction or revolution',
      visual: 'A roaring blaze'
    ),

    // === People & Roles ===
    'statue': (
      meaning: 'Leader or figurehead',
      visual: 'A monumental statue'
    ),
    'mask': (meaning: 'Deception or hidden', visual: 'A theatrical mask'),
    'banner': (
      meaning: 'Movement or cause',
      visual: 'A raised protest banner'
    ),

    // === Medicine & Health ===
    'caduceus': (
      meaning: 'Medicine or healing',
      visual: 'A winged caduceus staff'
    ),
    'syringe': (
      meaning: 'Vaccination or treatment',
      visual: 'A medical syringe'
    ),
    'hourglass': (
      meaning: 'Time or urgency',
      visual: 'A large hourglass'
    ),
  };

  /// Returns the visual description for a grammar key, or null if not found.
  static String? visualFor(String key) => symbols[key]?.visual;

  /// Returns the meaning for a grammar key, or null if not found.
  static String? meaningFor(String key) => symbols[key]?.meaning;

  /// Returns all grammar keys that relate to a given category.
  static List<String> keysForCategory(String category) {
    final String lower = category.toLowerCase();
    return symbols.entries
        .where(
          (MapEntry<String, ({String meaning, String visual})> e) =>
              e.value.meaning.toLowerCase().contains(lower),
        )
        .map(
          (MapEntry<String, ({String meaning, String visual})> e) => e.key,
        )
        .toList();
  }
}
