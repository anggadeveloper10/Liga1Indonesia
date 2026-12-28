class Competition {
  final String id;
  final String name;
  final String season;

  const Competition({
    required this.id,
    required this.name,
    required this.season,
  });

  factory Competition.fromJson(Map<String, dynamic> json) => Competition(
    id: json['id'].toString(),
    name: json['name']?.toString() ?? '',
    season: json['season']?.toString() ?? '',
  );
}
