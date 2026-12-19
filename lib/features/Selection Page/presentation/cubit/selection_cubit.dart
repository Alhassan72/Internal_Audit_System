import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/sync/server_sync_service.dart';
import '../../domain/entities/department_entity.dart';
import '../../domain/entities/process_entity.dart';
import '../../domain/usecases/get_departments_with_processes_usecase.dart';
import 'selection_state.dart';

class SelectionCubit extends Cubit<SelectionState> {
  final GetDepartmentsWithProcessesUseCase getDepartmentsUseCase;
  final ServerSyncService? syncService;

  SelectionCubit({
    required this.getDepartmentsUseCase,
    this.syncService,
  }) : super(const SelectionInitial());

  Future<void> loadDepartments() async {
    emit(const SelectionLoading());
    try {
      await syncService?.pullConfigFromServer();
      final departments = await getDepartmentsUseCase();
      final locked =
          await syncService?.getLockedProcessesForCurrentCycle() ?? const {};
      final firstDept = departments.isNotEmpty ? departments.first : null;
      final firstProc = _firstUnlocked(firstDept, locked);

      final now = DateTime.now();
      final formattedDate =
          '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';

      emit(
        SelectionLoaded(
          departments: departments,
          selectedDepartment: firstDept,
          selectedProcess: firstProc,
          lockedProcesses: locked,
          plannedDate: formattedDate,
        ),
      );
    } catch (_) {
      emit(const SelectionError('تعذر تحميل قائمة الإدارات والعمليات'));
    }
  }

  Future<void> refreshLocks() async {
    final current = state;
    if (current is! SelectionLoaded || syncService == null) return;
    final locked = await syncService!.getLockedProcessesForCurrentCycle();
    final selectedProc = current.selectedProcess != null &&
            locked.containsKey(current.selectedProcess!.id)
        ? _firstUnlocked(current.selectedDepartment, locked)
        : current.selectedProcess;
    emit(
      current.copyWith(
        lockedProcesses: locked,
        selectedProcess: selectedProc,
        clearProcess: selectedProc == null,
      ),
    );
  }

  ProcessEntity? _firstUnlocked(
    DepartmentEntity? dept,
    Map<int, LockedProcessInfo> locked,
  ) {
    if (dept == null) return null;
    for (final p in dept.processes) {
      if (!locked.containsKey(p.id)) return p;
    }
    return null;
  }

  void selectDepartment(DepartmentEntity department) {
    final current = state;
    if (current is! SelectionLoaded) return;

    final defaultProcess =
        _firstUnlocked(department, current.lockedProcesses);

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
    if (current.lockedProcesses.containsKey(process.id)) return;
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
