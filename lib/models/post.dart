enum PostType {
  text,
  image,
  video,
}

class Author {
  final String id;
  final String name;
  final String? imageUrl;
  final String? description;

  final String? language;

  const Author({
    required this.id,
    required this.name,
    this.imageUrl,
    this.description,
    this.language,
  });

  factory Author.fromJson(Map<String, dynamic> json) {
    return Author(
      id: json['id'],
      name: json['name'],
      imageUrl: json['imageUrl'],
      description: json['description'],
      language: json['language'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'description': description,
      'language': language,
    };
  }
}

class Post {
  final String id;
  final Author author;
  final DateTime date;
  final PostType type;
  final String title;
  final String? content; // For text posts
  final String? mediaUrl; // For image/video
  final String? externalLink;
  // Sefaria specific metadata
  final String? sefariaRef;
  final String? hebrewContent;
  final String? hebrewTitle;
  final bool isRead;

  const Post({
    required this.id,
    required this.author,
    required this.date,
    required this.type,
    required this.title,
    this.content,
    this.mediaUrl,
    this.externalLink,
    this.sefariaRef,
    this.hebrewContent,
    this.hebrewTitle,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author.toJson(),
      'date': date.toIso8601String(),
      'type': type.index,
      'title': title,
      'content': content,
      'mediaUrl': mediaUrl,
      'externalLink': externalLink,
      'sefariaRef': sefariaRef,
      'hebrewContent': hebrewContent,
      'hebrewTitle': hebrewTitle,
      'isRead': isRead,
    };
  }

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      author: Author.fromJson(json['author']),
      date: DateTime.parse(json['date']),
      type: PostType.values[json['type']],
      title: json['title'],
      content: json['content'],
      mediaUrl: json['mediaUrl'],
      externalLink: json['externalLink'],
      sefariaRef: json['sefariaRef'],
      hebrewContent: json['hebrewContent'],
      hebrewTitle: json['hebrewTitle'],
      isRead: json['isRead'] ?? false,
    );
  }

  Post copyWith({
    String? id,
    Author? author,
    DateTime? date,
    PostType? type,
    String? title,
    String? content,
    String? mediaUrl,
    String? externalLink,
    String? sefariaRef,
    String? hebrewContent,
    String? hebrewTitle,
    bool? isRead,
  }) {
    return Post(
      id: id ?? this.id,
      author: author ?? this.author,
      date: date ?? this.date,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      externalLink: externalLink ?? this.externalLink,
      sefariaRef: sefariaRef ?? this.sefariaRef,
      hebrewContent: hebrewContent ?? this.hebrewContent,
      hebrewTitle: hebrewTitle ?? this.hebrewTitle,
      isRead: isRead ?? this.isRead,
    );
  }
}
