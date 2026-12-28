class FantasyTeam {
  final String id;
  final String name;
  final String formation;
  final List<String> playerIds;
  final double budget;
  final int totalPoints;

  const FantasyTeam({
    required this.id,
    required this.name,
    this.formation = '4-4-2',
    this.playerIds = const [],
    this.budget = 100,
    this.totalPoints = 0,
  });

  factory FantasyTeam.fromJson(Map<String, dynamic> json) {
    return FantasyTeam(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      formation: json['formation']?.toString() ?? '4-4-2',
      playerIds: (json['playerIds'] as List<dynamic>? ?? [])
          .map((id) => id.toString())
          .toList(),
      budget: (json['budget'] as num?)?.toDouble() ?? 100,
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
    );
  }

  FantasyTeam copyWith({
    String? id,
    String? name,
    String? formation,
    List<String>? playerIds,
    double? budget,
    int? totalPoints,
  }) {
    return FantasyTeam(
      id: id ?? this.id,
      name: name ?? this.name,
      formation: formation ?? this.formation,
      playerIds: playerIds ?? this.playerIds,
      budget: budget ?? this.budget,
      totalPoints: totalPoints ?? this.totalPoints,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'formation': formation,
      'playerIds': playerIds,
      'budget': budget,
      'totalPoints': totalPoints,
    };
  }
}
