class Birthday {
  final int? id;
  final String? name;
  final int birthdate;
  final String? imagePath;
  final String? position;

  Birthday({
    this.id,
    required this.name,
    required this.birthdate,
    this.imagePath,
    this.position,
  });

  Map<String, dynamic> toMap() {
    final m = <String, dynamic>{
      'name': name,
      'birthdate': birthdate,
      'imagepath': imagePath,
      'position': position,
    };
    if (id != null) m['id'] = id;
    return m;
  }

  factory Birthday.fromMap(Map<String, dynamic> m) {
    return Birthday(
      id: m['id'] as int?,
      name: m['name'] as String,
      birthdate: m['birthdate'] as int,
      imagePath: m['imagepath'] as String?,
      position: m['position'] as String?,
    );
  }

  Birthday copyWith({
    int? id,
    String? name,
    int? birthdate,
    String? imagePath,
    String? position,
  }) {
    return Birthday(
      id: id ?? this.id,
      name: name ?? this.name,
      birthdate: birthdate ?? this.birthdate,
      imagePath: imagePath ?? this.imagePath,
      position: position ?? this.position,
    );
  }
}
