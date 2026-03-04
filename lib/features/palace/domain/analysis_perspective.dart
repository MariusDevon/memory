/// The analytical perspective that determines symbol size weighting
/// in a memory palace scene.
enum AnalysisPerspective {
  military('Military', 'Emphasises combat, weapons, and tactical elements'),
  political('Political', 'Emphasises leaders, treaties, and governance'),
  humanitarian('Humanitarian', 'Emphasises human impact and aid'),
  economic('Economic', 'Emphasises trade, resources, and financial effects'),
  legal('Legal', 'Emphasises laws, treaties, and judicial processes'),
  technological('Technological', 'Emphasises inventions, systems, and innovation');

  const AnalysisPerspective(this.label, this.description);

  final String label;
  final String description;
}
