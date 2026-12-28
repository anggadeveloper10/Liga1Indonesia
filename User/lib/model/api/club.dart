class Club {
  final String id;
  final String name;
  final String? shortName;
  final String? logoUrl;
  final String? city;
  final String? competitionName;
  final String? season;

  const Club({
    required this.id,
    required this.name,
    this.shortName,
    this.logoUrl,
    this.city,
    this.competitionName,
    this.season,
  });

  factory Club.fromJson(Map<String, dynamic> json) {
    final competition = json['competition'];
    return Club(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      shortName: json['shortName']?.toString(),
      logoUrl: json['logoUrl']?.toString(),
      city: json['city']?.toString(),
      competitionName: competition is Map
          ? competition['name']?.toString()
          : null,
      season: competition is Map ? competition['season']?.toString() : null,
    );
  }
}
