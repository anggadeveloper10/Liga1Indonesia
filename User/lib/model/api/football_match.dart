class FootballMatch {
  final String id;
  final String status;
  final DateTime kickoffAt;
  final bool kickoffTimeKnown;
  final String competitionName;
  final String homeClub;
  final String awayClub;
  final String? homeLogoUrl;
  final String? awayLogoUrl;
  final int? homeScore;
  final int? awayScore;

  const FootballMatch({
    required this.id,
    required this.status,
    required this.kickoffAt,
    this.kickoffTimeKnown = true,
    required this.competitionName,
    required this.homeClub,
    required this.awayClub,
    this.homeLogoUrl,
    this.awayLogoUrl,
    this.homeScore,
    this.awayScore,
  });

  factory FootballMatch.fromJson(Map<String, dynamic> json) {
    final homeClub = json['homeClub'] as Map;
    final awayClub = json['awayClub'] as Map;
    final competition = json['competition'] as Map;
    return FootballMatch(
      id: json['id'].toString(),
      status: json['status']?.toString() ?? 'scheduled',
      kickoffAt: DateTime.parse(json['kickoffAt'].toString()),
      kickoffTimeKnown: json['kickoffTimeKnown'] as bool? ?? true,
      competitionName: competition['name']?.toString() ?? '',
      homeClub: homeClub['name']?.toString() ?? '',
      awayClub: awayClub['name']?.toString() ?? '',
      homeLogoUrl: homeClub['logoUrl']?.toString(),
      awayLogoUrl: awayClub['logoUrl']?.toString(),
      homeScore: (json['homeScore'] as num?)?.toInt(),
      awayScore: (json['awayScore'] as num?)?.toInt(),
    );
  }
}
