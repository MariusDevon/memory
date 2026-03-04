/// Represents the 3x3 spatial grid sectors used for symbol placement
/// in memory palace scenes.
enum GridSector {
  center('CENTER', 'Core event or central concept'),
  centerNorth('CENTER-NORTH', 'Leader or ideology'),
  centerWest('CENTER-WEST', 'Initiating action'),
  centerSouth('CENTER-SOUTH', 'Major infrastructure or resource'),
  north('NORTH', 'Diplomacy or international institutions'),
  northEast('NORTH-EAST', 'Strategic attack or escalation'),
  east('EAST', 'Naval or economic conflict'),
  southEast('SOUTH-EAST', 'Infrastructure damage or economic consequence'),
  south('SOUTH', 'Resolution or aftermath'),
  southWest('SOUTH-WEST', 'Weapons or destruction'),
  west('WEST', 'Ground combat or tactical action'),
  northWest('NORTH-WEST', 'Key battle or turning point');

  const GridSector(this.label, this.defaultMeaning);

  final String label;
  final String defaultMeaning;
}
