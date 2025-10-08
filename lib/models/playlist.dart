class Playlist {
  final String id;
  final String name;
  final String ownerId;
  final List<String> videoIds;

  Playlist({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.videoIds,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      ownerId: json['ownerId'],
      videoIds: List<String>.from(json['videoIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'ownerId': ownerId,
    'videoIds': videoIds,
  };
}
