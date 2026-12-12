class Trip {
  final String id;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  const Trip({
    required this.id,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'destination': destination,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'notes': notes,
  };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json['id'] as String,
    destination: json['destination'] as String,
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    notes: (json['notes'] as String?) ?? '',
  );
}