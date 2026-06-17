import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/assignment_repository.dart';
import '../data/assignment_model.dart';
import '../../supervisors/data/model/supervisor_model.dart';
import '../../supervisors/data/model/area_detail_model.dart';
import '../../supervisors/data/supervisor_repository.dart';

class AssignmentViewModel extends ChangeNotifier {
  final AssignmentRepository _repository;
  final SupervisorRepository _supervisorRepository;

  AssignmentViewModel(this._repository, this._supervisorRepository);

  AssignmentSuggestionModel? suggestion;
  List<SupervisorModel> supervisors = [];
  bool isLoading = false;

  int? selectedSquareId;
  String selectedArea = "";
  int? selectedSupervisorId;
  int reportsCount = 0;
  bool isManualSelection = false; // Flag لضمان عدم مسح الاختيار اليدوي

  /// يعيد قائمة بالمربعات الجغرافية الفريدة المتاحة من قائمة المشرفين ومن الاقتراح التلقائي.
  List<AreaDetailModel> get allSquares {
    final Map<int, AreaDetailModel> squaresMap = {};

    // 1. أضف المربع المقترح أولاً لضمان وجوده في القائمة
    if (suggestion != null) {
      squaresMap[suggestion!.squareId] = AreaDetailModel(
        id: suggestion!.squareId,
        label: suggestion!.squareLabel,
        square: suggestion!.squareLabel,
      );
    }

    // 2. أضف مربعات المشرفين مع تحسين المسميات
    for (var s in supervisors) {
      for (var area in s.areaDetails) {
        if (area.id != 0) {
          squaresMap[area.id] = area;
        }
      }
    }

    return squaresMap.values.toList();
  }

  /// يعيد اسم المشرف المحدد حالياً.
  String get selectedSupervisorName {
    if (selectedSupervisorId == null) return "غير محدد";
    final s = supervisors.firstWhere(
      (element) => element.id == selectedSupervisorId,
      orElse:
          () => SupervisorModel(
            id: 0,
            name: "غير معروف",
            type: "",
            area: "",
            areaDetails: [],
          ),
    );
    return s.name;
  }

  String selectedWorkType = "كنس";
  final List<String> workTypes = ["كنس", "رفع"];

  /// يعيد قائمة المشرفين المفلترة بناءً على نوع العمل المختار.
  List<SupervisorModel> get filteredSupervisors {
    final typeToFilter = selectedWorkType == "كنس" ? "sweeping" : "lifting";
    return supervisors.where((s) => s.type.contains(typeToFilter)).toList();
  }

  /// يحمل اقتراح التعيين التلقائي لبلاغ ويملأ قائمة المشرفين.
  Future<void> loadAssignmentSuggestion(
    int reportId, {
    String? initialType,
  }) async {
    isLoading = true;
    notifyListeners();

    // نحدد نوع العمل المبدئي بناءً على نوع البلاغ إذا توفر
    if (initialType != null) {
      if (initialType.contains("كنس")) {
        selectedWorkType = "كنس";
      } else if (initialType.contains("رفع")) {
        selectedWorkType = "رفع";
      }
    }

    try {
      suggestion = await _repository.fetchSuggestion(reportId);
      supervisors = await _supervisorRepository.fetchAllSupervisors();

      if (suggestion != null) {
        selectedSquareId = suggestion!.squareId;
        selectedArea = suggestion!.squareLabel;
        selectedSupervisorId = suggestion!.supervisorId;
        reportsCount = suggestion!.reportsCount;
        isManualSelection = false; // إعادة ضبط عند التحميل الأولي
      } else if (supervisors.isNotEmpty) {
        selectedSupervisorId = supervisors.first.id;
      }
    } catch (e) {
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// يحدد المربع يدوياً ويحدث بيانات التوجيه آلياً.
  Future<void> setSquare(int squareId, String label) async {
    selectedSquareId = squareId;
    selectedArea = label;
    isManualSelection = false; // تغيير المربع يفتح المجال لاقتراح جديد
    notifyListeners();
    await _updateOrientation();
  }

  /// يحدد المشرف المختار يدوياً ويضبط نوع العمل ليناسب تخصص المشرف.
  void setSupervisor(int id) {
    selectedSupervisorId = id;
    isManualSelection = true; // تفعيل حماية الاختيار اليدوي

    // ضبط نوع العمل تلقائياً ليناسب تخصص المشرف المختار
    try {
      final supervisor = supervisors.firstWhere((s) => s.id == id);
      if (supervisor.type.contains("sweeping") ||
          supervisor.type.contains("كنس")) {
        selectedWorkType = "كنس";
      } else if (supervisor.type.contains("lifting") ||
          supervisor.type.contains("رفع")) {
        selectedWorkType = "رفع";
      }
    } catch (e) {}

    notifyListeners();
  }

  /// يغير نوع العمل ويجلب المشرف المتخصص لذلك المربع.
  Future<void> setWorkType(String type) async {
    selectedWorkType = type;
    isManualSelection = false; // تغيير النوع يطلب اقتراحاً جديداً
    notifyListeners();
    await _updateOrientation();
  }

  /// يجلب بيانات التوجيه (المشرف المسؤول) بناءً على المربع والنوع المختارين.
  Future<void> _updateOrientation() async {
    if (selectedSquareId == null || isManualSelection) return;

    isLoading = true;
    notifyListeners();

    try {
      final advancedData = await _repository.fetchSquareDetails(
        selectedSquareId!,
        selectedWorkType,
      );

      if (advancedData != null) {
        selectedSupervisorId = advancedData.supervisorId;
        reportsCount = advancedData.reportsCount;
        selectedArea = advancedData.squareLabel;
      }
    } catch (e) {
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// يرسل طلب التعيين النهائي إلى الخادم.
  Future<bool> sendAssignment(int reportId) async {
    if (selectedSupervisorId == null || selectedSquareId == null) return false;

    isLoading = true;
    notifyListeners();

    try {
      final success = await _repository.sendAssignment(
        reportId: reportId,
        supervisorId: selectedSupervisorId!,
      );
      return success;
    } catch (e) {
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
