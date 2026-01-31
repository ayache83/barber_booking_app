class Barber {
  final String id;
  final String name;
  final String specialty;
  final bool isActive;
  final String? imageUrl;

  Barber({
    required this.id,
    required this.name,
    this.specialty = 'حلاق محترف',
    this.isActive = true,
    this.imageUrl,
  });

  Barber copyWith({
    String? id,
    String? name,
    String? specialty,
    bool? isActive,
    String? imageUrl,
  }) {
    return Barber(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      isActive: isActive ?? this.isActive,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'is_active': isActive,
      'image_url': imageUrl,
    };
  }

  factory Barber.fromMap(Map<String, dynamic> map) {
    return Barber(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? 'حلاق محترف',
      isActive: map['is_active'] ?? map['isActive'] ?? true,
      imageUrl: map['image_url'] ?? map['imageUrl'],
    );
  }
}
