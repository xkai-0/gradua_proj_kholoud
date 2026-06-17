class AssignmentSuggestionModel {
  final int squareId;
  final String squareLabel;
  final int? supervisorId;
  final String supervisorName;
  final int reportsCount;

  AssignmentSuggestionModel({
    required this.squareId,
    required this.squareLabel,
    this.supervisorId,
    required this.supervisorName,
    required this.reportsCount,
  });

  /// ينشئ [AssignmentSuggestionModel] من خريطة JSON.
  factory AssignmentSuggestionModel.fromJson(Map<String, dynamic> json) {
    return AssignmentSuggestionModel(
      squareId: json['id'] ?? 0,
      squareLabel: json['label'] ?? "غير محدد",
      supervisorId: json['supervisor_id'], // نسمح بـ null هنا
      supervisorName: json['supervisor_name'] ?? "غير معين",
      reportsCount: json['reports_count'] ?? 0,
    );
  }
}
