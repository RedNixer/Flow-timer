class Stat {
  final DateTime date;
  final int durationSeconds;
  final String workoutType;
  final int? reactionTimeMs; // For reaction game stats
  final int? roundsCompleted;
  final String? workoutTitle;

  Stat({
    required this.date,
    required this.durationSeconds,
    required this.workoutType,
    this.reactionTimeMs,
    this.roundsCompleted,
    this.workoutTitle,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'durationSeconds': durationSeconds,
      'workoutType': workoutType,
      'reactionTimeMs': reactionTimeMs,
      'roundsCompleted': roundsCompleted,
      'workoutTitle': workoutTitle,
    };
  }

  factory Stat.fromJson(Map<String, dynamic> json) {
    return Stat(
      date: DateTime.parse(json['date']),
      durationSeconds: json['durationSeconds'] ?? 0,
      workoutType: json['workoutType'] ?? 'timer',
      reactionTimeMs: json['reactionTimeMs'],
      roundsCompleted: json['roundsCompleted'],
      workoutTitle: json['workoutTitle'],
    );
  }
}
