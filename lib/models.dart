class Personaje {
  final int id;
  final String name;
  final String species;
  final String gender;
  final String image;
  final String location;
  final int episodeCount;

  Personaje({
    required this.id,
    required this.name,
    required this.species,
    required this.gender,
    required this.image,
    required this.location,
    required this.episodeCount,
  });

  factory Personaje.fromJson(Map<String, dynamic> json) => Personaje(
    id: int.tryParse(json['id'].toString()) ?? 0,
    name: json['name'] ?? '',
    species: json['species'] ?? '',
    gender: json['gender'] ?? '',
    image: json['image'] ?? '',
    location: json['location']?['name'] ?? json['location']?.toString() ?? '',
    episodeCount: (json['episode'] as List?)?.length ?? json['episodeCount'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'species': species,
    'gender': gender,
    'image': image,
    'location': location,
    'episodeCount': episodeCount,
  };
}
