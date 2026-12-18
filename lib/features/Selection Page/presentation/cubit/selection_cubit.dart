import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/department_entity.dart';
import '../../domain/entities/process_entity.dart';
import '../../domain/usecases/get_departments_with_processes_usecase.dart';
import 'selection_state.dart';

class SelectionCubit extends Cubit<SelectionState> {
  final GetDepartmentsWithProcessesUseCase getDepartmentsUseCase;

  SelectionCubit({required this.getDepartmentsUseCase})
      : super(const SelectionInitial());

  Future<void> loadDepartments() async {
    emit(const SelectionLoading());
    try {
      final departments = await getDepartmentsUseCase();
      final firstDept = departments.isNotEmpty ? departments.first : null;
      final firstProc = firstDept != null && firstDept.processes.isNotEmpty
          ? firstDept.processes.first
          : null;

      final now = DateTime.now();
      final formattedDate =
          '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';

      emit(
        SelectionLoaded(
          departments: departments,
          selectedDepartment: firstDept,
          selectedProcess: firstProc,
          plannedDate: formattedDate,
        ),
      );
    } catch (_) {
      emit(const SelectionError('تعذر تحميل قائمة الإدارات والعمليات'));
    }
  }

  void selectDepartment(DepartmentEntity department) {
    final current = state;
    if (current is! SelectionLoaded) return;

    final defaultProcess =
        department.processes.isNotEmpty ? department.processes.first : null;

    emit(
      current.copyWith(
        selectedDepartment: department,
        selectedProcess: defaultProcess,
        clearProcess: defaultProcess == null,
      ),
    );
  }

  void selectProcess(ProcessEntity process) {
    final current = state;
    if (current is! SelectionLoaded) return;
    emit(current.copyWith(selectedProcess: process));
  }

  void updatePlannedDate(String date) {
    final current = state;
    if (current is! SelectionLoaded) return;
    emit(current.copyWith(plannedDate: date));
  }

  void updateSearchQuery(String query) {
    final current = state;
    if (current is! SelectionLoaded) return;
    emit(current.copyWith(searchQuery: query));
  }
}
