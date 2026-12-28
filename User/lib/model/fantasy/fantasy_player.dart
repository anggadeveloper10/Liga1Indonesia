enum PlayerPosition {
  goalkeeper,
  defender,
  midfielder,
  forward,
}

class FantasyPlayer {
  final String id;
  final String name;
  final String clubId;
  final String clubName;
  final String? photoUrl;
  final PlayerPosition position;
  final double price;
  final int totalPoints;
  final int goals;
  final int assists;
  final int cleanSheets;

  const FantasyPlayer({
    required this.id,
    required this.name,
    required this.clubId,
    required this.clubName,
    this.photoUrl,
    required this.position,
    required this.price,
    this.totalPoints = 0,
    this.goals = 0,
    this.assists = 0,
    this.cleanSheets = 0,
  });

  factory FantasyPlayer.fromJson(Map<String, dynamic> json) {
    return FantasyPlayer(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      clubId: json['clubId'].toString(),
      clubName: json['clubName'] ?? '',
      photoUrl: json['photoUrl'],
      position: PlayerPosition.values.firstWhere(
        (position) => position.name == json['position'],
        orElse: () => PlayerPosition.midfielder,
      ),
      price: (json['price'] as num).toDouble(),
      totalPoints: json['totalPoints'] ?? 0,
      goals: json['goals'] ?? 0,
      assists: json['assists'] ?? 0,
      cleanSheets: json['cleanSheets'] ?? 0,
    );
  }

  String get positionLabel {
    switch (position) {
      case PlayerPosition.goalkeeper:
        return 'GK';
      case PlayerPosition.defender:
        return 'DEF';
      case PlayerPosition.midfielder:
        return 'MID';
      case PlayerPosition.forward:
        return 'FWD';
    }
  }
}
