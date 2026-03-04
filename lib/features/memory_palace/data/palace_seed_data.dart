import 'package:memory/features/memory_palace/data/palace_generator.dart';
import 'package:memory/features/memory_palace/domain/analysis_perspective.dart';
import 'package:memory/features/memory_palace/domain/grid_sector.dart';
import 'package:memory/features/memory_palace/domain/memory_palace_scene.dart';
import 'package:memory/features/memory_palace/domain/palace_symbol.dart';
import 'package:memory/features/memory_palace/domain/symbol_size.dart';

/// Sample memory palace scenes demonstrating the system across
/// different subjects and perspectives.
final List<MemoryPalaceScene> palaceSeedData = <MemoryPalaceScene>[
  _iranIraqWar,
  _digitalRevolution,
];

// ---------------------------------------------------------------------------
// Scene 1: Iran-Iraq War (Military perspective)
// ---------------------------------------------------------------------------

final MemoryPalaceScene _iranIraqWar = PalaceGenerator.createScene(
  id: 'iran_iraq_war',
  title: 'The Iran-Iraq War (1980–1988)',
  environment: 'desert battlefield',
  perspective: AnalysisPerspective.military,
  symbols: const <PalaceSymbol>[
    PalaceSymbol(
      concept: 'The border conflict between Iran and Iraq',
      symbolDescription:
          'A massive cracked border wall shaped like a river dividing '
          'two territories.',
      sector: GridSector.center,
      size: SymbolSize.dominant,
      grammarKey: 'wall',
    ),
    PalaceSymbol(
      concept: 'Saddam Hussein\'s leadership and war ambitions',
      symbolDescription:
          'A statue of Saddam Hussein standing on the wall.',
      sector: GridSector.centerNorth,
      size: SymbolSize.primary,
      grammarKey: 'statue',
    ),
    PalaceSymbol(
      concept: 'Iraqi invasion of Iran',
      symbolDescription:
          'A single Iraqi tank breaking through the wall.',
      sector: GridSector.centerWest,
      size: SymbolSize.primary,
      grammarKey: 'tank',
    ),
    PalaceSymbol(
      concept: 'UN resolutions and international diplomacy',
      symbolDescription:
          'A glowing United Nations resolution document '
          'descending from the sky.',
      sector: GridSector.north,
      size: SymbolSize.secondary,
      grammarKey: 'scroll',
    ),
    PalaceSymbol(
      concept: 'Strategic missile attacks on cities',
      symbolDescription:
          'A missile striking a Middle Eastern city skyline.',
      sector: GridSector.northEast,
      size: SymbolSize.primary,
      grammarKey: 'missile',
    ),
    PalaceSymbol(
      concept: 'Persian Gulf tanker war',
      symbolDescription:
          'A burning oil tanker in the Persian Gulf.',
      sector: GridSector.east,
      size: SymbolSize.primary,
      grammarKey: 'ship',
    ),
    PalaceSymbol(
      concept: 'Oil infrastructure destruction',
      symbolDescription: 'A cracked oil pipeline leaking oil.',
      sector: GridSector.southEast,
      size: SymbolSize.secondary,
      grammarKey: 'pipeline',
    ),
    PalaceSymbol(
      concept: 'Oil refinery attacks',
      symbolDescription: 'A burning oil refinery.',
      sector: GridSector.centerSouth,
      size: SymbolSize.primary,
      grammarKey: 'factory',
    ),
    PalaceSymbol(
      concept: 'Ceasefire and war\'s end',
      symbolDescription: 'A white dove representing ceasefire.',
      sector: GridSector.south,
      size: SymbolSize.secondary,
      grammarKey: 'dove',
    ),
    PalaceSymbol(
      concept: 'Chemical weapons attacks',
      symbolDescription:
          'A green chemical gas cloud shaped like a skull.',
      sector: GridSector.southWest,
      size: SymbolSize.primary,
      grammarKey: 'skull',
    ),
    PalaceSymbol(
      concept: 'Trench warfare and human-wave attacks',
      symbolDescription:
          'A muddy trench with a martyr banner and plastic key.',
      sector: GridSector.west,
      size: SymbolSize.primary,
      grammarKey: 'trench',
    ),
    PalaceSymbol(
      concept: 'Battle of Khorramshahr — key turning point',
      symbolDescription: 'A shattered Persian city gate.',
      sector: GridSector.northWest,
      size: SymbolSize.primary,
      grammarKey: 'gate',
    ),
  ],
  explanatoryText: '''The Iran-Iraq War (1980–1988) was one of the longest and deadliest conflicts of the 20th century. Triggered by territorial disputes and ideological rivalry between Saddam Hussein's Ba'athist Iraq and Ayatollah Khomeini's revolutionary Iran, the war lasted eight years and cost over one million lives.

Iraq launched a surprise invasion in September 1980, hoping to exploit post-revolutionary chaos in Iran. The initial advance captured key border regions, but Iran's fierce resistance — particularly at the Battle of Khorramshahr — turned the tide.

The conflict saw some of the most devastating warfare since World War II: trench warfare reminiscent of WWI, chemical weapons attacks on soldiers and civilians, and the "War of the Cities" where both sides launched missiles at each other's capitals.

The Persian Gulf became a secondary theatre, with both nations attacking oil tankers in the so-called "Tanker War," threatening global oil supplies and drawing international naval forces into the region.

The United Nations passed Resolution 598 calling for a ceasefire, which Iran finally accepted in July 1988. The war ended with no clear victor, borders essentially unchanged, and both nations economically devastated.''',
);

// ---------------------------------------------------------------------------
// Scene 2: The Digital Revolution (Technological perspective)
// ---------------------------------------------------------------------------

final MemoryPalaceScene _digitalRevolution = PalaceGenerator.createScene(
  id: 'digital_revolution',
  title: 'The Digital Revolution (1970–2000)',
  environment: 'futuristic laboratory cityscape',
  perspective: AnalysisPerspective.technological,
  symbols: const <PalaceSymbol>[
    PalaceSymbol(
      concept: 'The personal computer revolution',
      symbolDescription:
          'A colossal glowing circuit board shaped like a monolith, '
          'with pathways branching outward.',
      sector: GridSector.center,
      size: SymbolSize.dominant,
      grammarKey: 'circuit',
    ),
    PalaceSymbol(
      concept: 'Silicon Valley visionaries (Jobs, Gates, Wozniak)',
      symbolDescription:
          'A towering statue holding a microchip aloft like a torch.',
      sector: GridSector.centerNorth,
      size: SymbolSize.primary,
      grammarKey: 'statue',
    ),
    PalaceSymbol(
      concept: 'The invention of the microprocessor',
      symbolDescription:
          'A massive golden key inserted into the circuit monolith, '
          'sparking with electricity.',
      sector: GridSector.centerWest,
      size: SymbolSize.primary,
      grammarKey: 'key',
    ),
    PalaceSymbol(
      concept: 'The World Wide Web',
      symbolDescription:
          'A grand stone bridge made of glowing fibre-optic cables '
          'spanning a digital canyon.',
      sector: GridSector.north,
      size: SymbolSize.primary,
      grammarKey: 'bridge',
    ),
    PalaceSymbol(
      concept: 'The dot-com boom and rapid expansion',
      symbolDescription:
          'A rocket launching from a server tower, trailing a '
          'stream of golden coins.',
      sector: GridSector.northEast,
      size: SymbolSize.primary,
      grammarKey: 'rocket',
    ),
    PalaceSymbol(
      concept: 'E-commerce and the new economy',
      symbolDescription:
          'A bustling market stall with holographic goods '
          'floating above it.',
      sector: GridSector.east,
      size: SymbolSize.primary,
      grammarKey: 'market',
    ),
    PalaceSymbol(
      concept: 'The dot-com crash',
      symbolDescription:
          'Cracked golden coins scattered around a broken '
          'server rack.',
      sector: GridSector.southEast,
      size: SymbolSize.secondary,
      grammarKey: 'coin',
    ),
    PalaceSymbol(
      concept: 'Telecommunications infrastructure',
      symbolDescription:
          'An orbiting satellite beaming light down to '
          'the cityscape below.',
      sector: GridSector.centerSouth,
      size: SymbolSize.primary,
      grammarKey: 'satellite',
    ),
    PalaceSymbol(
      concept: 'Open-source movement and digital freedom',
      symbolDescription:
          'A blazing torch illuminating an open book of source code.',
      sector: GridSector.southWest,
      size: SymbolSize.secondary,
      grammarKey: 'torch',
    ),
    PalaceSymbol(
      concept: 'The standardisation of the Internet',
      symbolDescription:
          'A large ancient scroll unrolled, covered in network '
          'protocol diagrams.',
      sector: GridSector.south,
      size: SymbolSize.secondary,
      grammarKey: 'scroll',
    ),
    PalaceSymbol(
      concept: 'Manufacturing and hardware production',
      symbolDescription:
          'A large iron gear meshed with smaller gears, driving '
          'a conveyor belt of circuit boards.',
      sector: GridSector.west,
      size: SymbolSize.primary,
      grammarKey: 'gear',
    ),
    PalaceSymbol(
      concept: 'Moore\'s Law — the exponential growth turning point',
      symbolDescription:
          'A mountain peak with a glowing compass at its summit, '
          'pointing upward.',
      sector: GridSector.northWest,
      size: SymbolSize.secondary,
      grammarKey: 'compass',
    ),
  ],
  explanatoryText: '''The Digital Revolution transformed human civilisation between 1970 and 2000, shifting society from mechanical and analogue technology to digital electronics at an unprecedented pace.

It began with the invention of the microprocessor in 1971 — the Intel 4004 — which placed computing power onto a single chip. This breakthrough made personal computers possible, and visionaries like Steve Jobs, Bill Gates, and Steve Wozniak brought computing to ordinary households.

The IBM PC (1981) and Apple Macintosh (1984) established computing as a consumer product. Meanwhile, Moore's Law — the observation that transistor density doubles roughly every two years — drove exponential improvements in speed and cost.

The creation of the World Wide Web by Tim Berners-Lee in 1989 connected these computers into a global information network. By the mid-1990s, the Internet had become a platform for commerce, communication, and culture.

The dot-com boom of the late 1990s saw explosive investment in Internet businesses, creating vast new wealth. E-commerce, search engines, and social platforms began reshaping every industry. When the bubble burst in 2000, it destroyed many ventures but left behind robust infrastructure.

The open-source movement — Linux, Apache, and others — ensured that the tools of the revolution remained accessible to all, while telecommunications satellites and fibre-optic networks created the physical backbone of the connected world.''',
);
