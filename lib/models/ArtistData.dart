class ArtistData {
  final String name;
  final String id;

  ArtistData({
    required this.name,
    required this.id,
  });

  factory ArtistData.fromJson(Map<String, dynamic> json) {
    return ArtistData(
      name: json['Name'],
      id: json['Id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Id': id,
    };
  }
}