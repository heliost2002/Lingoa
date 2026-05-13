class Character {
  final String id;
  final String name;
  final String assetPath;
  final String videoPath;
  final String voice;
  final bool isFeatured;

  Character({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.videoPath,
    required this.voice,
    this.isFeatured = false,
  });
}

final List<Character> characters = [
  // Featured tutors (with video)
  Character(
    id: 'skye',
    name: 'Skye',
    assetPath: 'assets/images/characters/skye.png',
    videoPath: 'assets/images/characters/skye.mp4',
    voice: 'Standard',
    isFeatured: true,
  ),
  Character(
    id: 'leo',
    name: 'Leo',
    assetPath: 'assets/images/characters/leo.png',
    videoPath: 'assets/images/characters/leo.mp4',
    voice: 'Standard',
    isFeatured: true,
  ),
  // Other tutors (with video)
  Character(
    id: 'anna',
    name: 'Anna',
    assetPath: 'assets/images/characters/anna.png',
    videoPath: 'assets/images/characters/anna.mp4',
    voice: 'Standard',
  ),
  Character(
    id: 'felix',
    name: 'Felix',
    assetPath: 'assets/images/characters/felix.png',
    videoPath: 'assets/images/characters/felix.mp4',
    voice: 'Standard',
  ),
  Character(
    id: 'max',
    name: 'Max',
    assetPath: 'assets/images/characters/max.png',
    videoPath: 'assets/images/characters/max.mp4',
    voice: 'Standard',
  ),
  Character(
    id: 'emma',
    name: 'Emma',
    assetPath: 'assets/images/characters/emma.png',
    videoPath: 'assets/images/characters/emma.mp4',
    voice: 'Standard',
  ),
  // Characters without video (fallback to static images)
  Character(
    id: 'sophie',
    name: 'Sophie',
    assetPath: 'assets/images/characters/sophie.png',
    videoPath: 'assets/images/characters/sophie.png', // Fallback
    voice: 'Natural',
  ),
  Character(
    id: 'lena',
    name: 'Lena',
    assetPath: 'assets/images/characters/lena.png',
    videoPath: 'assets/images/characters/lena.png', // Fallback
    voice: 'Natural',
  ),
  Character(
    id: 'jonas',
    name: 'Jonas',
    assetPath: 'assets/images/characters/jonas.png',
    videoPath: 'assets/images/characters/jonas.png', // Fallback
    voice: 'Standard',
  ),
  Character(
    id: 'mia',
    name: 'Mia',
    assetPath: 'assets/images/characters/mia.png',
    videoPath: 'assets/images/characters/mia.png', // Fallback
    voice: 'Standard',
  ),
  Character(
    id: 'noah',
    name: 'Noah',
    assetPath: 'assets/images/characters/noah.png',
    videoPath: 'assets/images/characters/noah.png', // Fallback
    voice: 'Natural',
  ),
];
