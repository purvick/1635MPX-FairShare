class Member {
  final String id, name;
  final int points;
  const Member({required this.id, required this.name, this.points = 0});

  Member copyWith({int? points}) =>
      Member(id: id, name: name, points: points ?? this.points);

  factory Member.fromJson(Map<String, dynamic> j) =>
      Member(id: j['id'], name: j['name'], points: j['points'] ?? 0);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'points': points};
}