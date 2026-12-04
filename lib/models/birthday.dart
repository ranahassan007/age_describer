class Birthday {
  final String id;
  final String name;
  final DateTime date;

  const Birthday({required this.id, required this.name, required this.date});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'date': date.toIso8601String(),
      };

  factory Birthday.fromJson(Map<String, dynamic> json) => Birthday(
        id: json['id'] as String,
        name: json['name'] as String,
        date: DateTime.parse(json['date'] as String),
      );
}
