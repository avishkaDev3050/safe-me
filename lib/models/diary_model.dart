class DiaryModel {
  final String? diaryId;
  final String title;
  final String description;
  final DateTime date;
  final String pin;

  DiaryModel({
    this.diaryId,
    required this.title,
    required this.description,
    required this.date,
    required this.pin,
  });

  // Create a copy with an updated ID
  DiaryModel copyWith({String? diaryId, required String description, required String title}) {
    return DiaryModel(
      diaryId: diaryId ?? this.diaryId,
      title: title,
      description: description,
      date: date,
      pin: pin,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'pin': pin,
    };
  }

  factory DiaryModel.fromJson(Map<String, dynamic> json) {
    return DiaryModel(
      diaryId: json['diaryId'], // This might be null if not in JSON
      title: json['title'],
      description: json['description'],
      date: DateTime.parse(json['date']),
      pin: json['pin'],
    );
  }
}