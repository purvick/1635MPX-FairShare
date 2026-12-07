class Chore {
  final String id, title, status; // unassigned | pending | done
  final int points;
  final String? assignedTo, lastAssignedTo;

  const Chore({
    required this.id,
    required this.title,
    this.points = 10,
    this.status = 'unassigned',
    this.assignedTo,
    this.lastAssignedTo,
  });

  Chore copyWith({String? status, String? assignedTo, String? lastAssignedTo}) => Chore(
        id: id,
        title: title,
        points: points,
        status: status ?? this.status,
        assignedTo: assignedTo ?? this.assignedTo,
        lastAssignedTo: lastAssignedTo ?? this.lastAssignedTo,
      );

  factory Chore.fromJson(Map<String, dynamic> j) => Chore(
        id: j['id'],
        title: j['title'],
        points: j['points'] ?? 10,
        status: j['status'] ?? 'unassigned',
        assignedTo: j['assignedTo'],
        lastAssignedTo: j['lastAssignedTo'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'points': points,
        'status': status,
        'assignedTo': assignedTo,
        'lastAssignedTo': lastAssignedTo,
      };
}