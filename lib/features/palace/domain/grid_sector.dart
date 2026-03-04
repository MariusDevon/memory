/// The 12-position memory palace grid: 3x3 spatial sectors + 3 depth layers.
///
/// The spatial grid provides directional meaning:
///   NW  |  N  |  NE
///   ----+-----+----
///    W  |  C  |  E
///   ----+-----+----
///   SW  |  S  |  SE
///
/// Three depth layers add foreground / midground / background placement,
/// giving 12 total addressable positions per scene image.
enum GridSector {
  // ── Spatial 3x3 ──────────────────────────────────────────────
  center('CENTER', 'Core concept — largest, visually dominant'),
  north('NORTH', 'Diplomacy or institutions'),
  northEast('NORTH-EAST', 'Escalation or attack'),
  east('EAST', 'Economic or maritime conflict'),
  southEast('SOUTH-EAST', 'Infrastructure damage or economic consequence'),
  south('SOUTH', 'Resolution or aftermath'),
  southWest('SOUTH-WEST', 'Weapons or destruction'),
  west('WEST', 'Ground combat or tactical action'),
  northWest('NORTH-WEST', 'Key battle or turning point'),

  // ── Depth layers ─────────────────────────────────────────────
  foreground('FOREGROUND', 'Closest to viewer — immediate detail'),
  midground('MIDGROUND', 'Middle depth — contextual element'),
  background('BACKGROUND', 'Farthest — atmospheric or environmental');

  const GridSector(this.label, this.defaultMeaning);

  final String label;
  final String defaultMeaning;

  /// The 9 spatial-only sectors (no depth layers).
  static const List<GridSector> spatialOnly = <GridSector>[
    center, north, northEast, east, southEast, south, southWest, west, northWest,
  ];

  /// The 3 depth-layer sectors.
  static const List<GridSector> depthOnly = <GridSector>[
    foreground, midground, background,
  ];

  /// All 12 sectors in the recommended prompt/walk order.
  static const List<GridSector> walkOrder = <GridSector>[
    center, west, northWest, north, northEast, east, southEast, south, southWest,
    foreground, midground, background,
  ];
}
