class FantasyLeague {
  final String id;
  final String name;
  final int memberCount;
  final int totalPoints;
  final int? rank;
  final bool isPrivate;
  final String? inviteCode;

  const FantasyLeague({
    required this.id,
    required this.name,
    this.memberCount = 1,
    this.totalPoints = 0,
    this.rank,
    this.isPrivate = false,
    this.inviteCode,
  });

  factory FantasyLeague.fromJson(Map<String, dynamic> json) {
    return FantasyLeague(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      memberCount: (json['memberCount'] as num?)?.toInt() ?? 1,
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
      rank: (json['rank'] as num?)?.toInt(),
      isPrivate: json['isPrivate'] as bool? ?? false,
      inviteCode: json['inviteCode']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'memberCount': memberCount,
      'totalPoints': totalPoints,
      'rank': rank,
      'isPrivate': isPrivate,
      'inviteCode': inviteCode,
    };
  }
}
