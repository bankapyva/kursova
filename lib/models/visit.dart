class Visit {
  final int? id;
  final int userId;
  final String date;
  final String time;
  final String type;
  final String diagnosis;

  Visit({
    this.id,
    required this.userId,
    required this.date,
    required this.time,
    required this.type,
    required this.diagnosis,
  });

  Map<String, dynamic> toMap() => {
    "id": id,
    "user_id": userId,
    "date": date,
    "time": time,
    "type": type,
    "diagnosis": diagnosis,
  };

  factory Visit.fromMap(Map<String, dynamic> map) => Visit(
    id: map["id"],
    userId: map["user_id"],
    date: map["date"],
    time: map["time"],
    type: map["type"],
    diagnosis: map["diagnosis"],
  );
}
