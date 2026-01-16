enum ObjectStatus {
  lost,
  found,
}

enum ObjectCategory {
  electronics,
  documents,
  clothing,
  accessories,
  keys,
  bags,
  books,
  jewelry,
  sports,
  other,
}

extension ObjectStatusExtension on ObjectStatus {
  String get displayName {
    switch (this) {
      case ObjectStatus.lost:
        return 'Perdu';
      case ObjectStatus.found:
        return 'Trouvé';
    }
  }

  String get value {
    switch (this) {
      case ObjectStatus.lost:
        return 'lost';
      case ObjectStatus.found:
        return 'found';
    }
  }

  static ObjectStatus fromString(String value) {
    switch (value) {
      case 'lost':
        return ObjectStatus.lost;
      case 'found':
        return ObjectStatus.found;
      default:
        return ObjectStatus.lost;
    }
  }
}

extension ObjectCategoryExtension on ObjectCategory {
  String get displayName {
    switch (this) {
      case ObjectCategory.electronics:
        return 'Électronique';
      case ObjectCategory.documents:
        return 'Documents';
      case ObjectCategory.clothing:
        return 'Vêtements';
      case ObjectCategory.accessories:
        return 'Accessoires';
      case ObjectCategory.keys:
        return 'Clés';
      case ObjectCategory.bags:
        return 'Sacs';
      case ObjectCategory.books:
        return 'Livres';
      case ObjectCategory.jewelry:
        return 'Bijoux';
      case ObjectCategory.sports:
        return 'Sports';
      case ObjectCategory.other:
        return 'Autre';
    }
  }

  String get value {
    return name;
  }

  static ObjectCategory fromString(String value) {
    switch (value) {
      case 'electronics':
        return ObjectCategory.electronics;
      case 'documents':
        return ObjectCategory.documents;
      case 'clothing':
        return ObjectCategory.clothing;
      case 'accessories':
        return ObjectCategory.accessories;
      case 'keys':
        return ObjectCategory.keys;
      case 'bags':
        return ObjectCategory.bags;
      case 'books':
        return ObjectCategory.books;
      case 'jewelry':
        return ObjectCategory.jewelry;
      case 'sports':
        return ObjectCategory.sports;
      case 'other':
        return ObjectCategory.other;
      default:
        return ObjectCategory.other;
    }
  }
}

class ObjectModel {
  final String? id;
  final String titre;
  final String description;
  final ObjectCategory category;
  final String location;
  final DateTime date;
  final ObjectStatus status;
  final String? imageUrl;
  final String userId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? userEmail;
  final String? userName;

  ObjectModel({
    this.id,
    required this.titre,
    required this.description,
    required this.category,
    required this.location,
    required this.date,
    required this.status,
    this.imageUrl,
    required this.userId,
    this.createdAt,
    this.updatedAt,
    this.userEmail,
    this.userName,
  });

  factory ObjectModel.fromJson(Map<String, dynamic> json) {
    return ObjectModel(
      id: json['id'] as String?,
      titre: json['title'] as String,
      description: json['description'] as String,
      category: ObjectCategoryExtension.fromString(json['category'] as String),
      location: json['location'] as String,
      date: DateTime.parse(json['date'] as String),
      status: ObjectStatusExtension.fromString(json['status'] as String),
      imageUrl: json['image_url'] as String?,
      userId: json['user_id'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      userEmail: json['user_email'] as String?,
      userName: json['user_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': titre,
      'description': description,
      'category': category.value,
      'location': location,
      'date': date.toIso8601String(),
      'status': status.value,
      'image_url': imageUrl,
      'user_id': userId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  ObjectModel copyWith({
    String? id,
    String? titre,
    String? description,
    ObjectCategory? category,
    String? location,
    DateTime? date,
    ObjectStatus? status,
    String? imageUrl,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userEmail,
    String? userName,
  }) {
    return ObjectModel(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      date: date ?? this.date,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
    );
  }
}
