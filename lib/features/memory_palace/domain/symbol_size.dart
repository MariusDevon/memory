/// Visual hierarchy level for symbols in a memory palace scene.
enum SymbolSize {
  dominant('Dominant monument', 'Very large — anchors the entire scene'),
  primary('Primary symbol', 'Medium — key supporting concepts'),
  secondary('Secondary symbol', 'Small — contextual details');

  const SymbolSize(this.label, this.description);

  final String label;
  final String description;
}
