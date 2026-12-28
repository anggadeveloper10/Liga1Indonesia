class Standing {
  final String clubName;
  final String? logoUrl;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalDifference;
  final int points;

  const Standing({
    required this.clubName,
    this.logoUrl,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalDifference,
    required this.points,
  });

  factory Standing.fromJson(Map<String, dynamic> json) {
    final club = json['club'] as Map;
    return Standing(
      clubName: club['name']?.toString() ?? '',
      logoUrl: club['logoUrl']?.toString(),
      played: (json['played'] as num?)?.toInt() ?? 0,
      won: (json['won'] as num?)?.toInt() ?? 0,
      drawn: (json['drawn'] as num?)?.toInt() ?? 0,
      lost: (json['lost'] as num?)?.toInt() ?? 0,
      goalDifference: (json['goalDifference'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
    );
  }
}
