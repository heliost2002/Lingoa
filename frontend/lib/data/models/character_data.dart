class Character {
  final String name;
  final String assetPath;
  final String voice;

  Character({required this.name, required this.assetPath, required this.voice});
}

final List<Character> characters = [
  Character(
      name: 'Tama',
      assetPath: 'assets/images/characters/tama.png',
      voice: 'Standard'),
  Character(
      name: 'Skye',
      assetPath: 'assets/images/characters/skye.png',
      voice: 'Standard'),
  Character(
      name: 'Susan',
      assetPath: 'assets/images/characters/susan.png',
      voice: 'Standard'),
  Character(
      name: 'Alisha',
      assetPath: 'assets/images/characters/alisha.png',
      voice: 'Standard'),
];
