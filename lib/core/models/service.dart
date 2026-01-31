class Service {
  final String id;
  final String name;
  final double price;
  final int durationMinutes;
  final String? imageUrl;
  final bool showOnHome;
  final String? sectionId;

  Service({
    required this.id,
    required this.name,
    required this.price,
    required this.durationMinutes,
    this.imageUrl,
    this.showOnHome = true,
    this.sectionId,
  });

  // Convert a Service object into a Map object
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'duration_minutes': durationMinutes,
      'image_url': imageUrl,
      'show_on_home': showOnHome,
      'section_id': sectionId,
    };
  }

  // Extract a Service object from a Map object
  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      price: map['price']?.toDouble() ?? 0.0,
      durationMinutes:
          map['duration_minutes']?.toInt() ??
          map['durationMinutes']?.toInt() ??
          0,
      imageUrl: map['image_url'] ?? map['imageUrl'],
      showOnHome: map['show_on_home'] ?? map['showOnHome'] ?? true,
      sectionId: map['section_id'] ?? map['sectionId'],
    );
  }

  // Create a copy of Service with modified properties
  Service copyWith({
    String? id,
    String? name,
    double? price,
    int? durationMinutes,
    String? imageUrl,
    bool? showOnHome,
    String? sectionId,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      imageUrl: imageUrl ?? this.imageUrl,
      showOnHome: showOnHome ?? this.showOnHome,
      sectionId: sectionId ?? this.sectionId,
    );
  }
}
