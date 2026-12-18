// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/database/app_database.dart';
import 'core/strings/app_strings.dart';
import 'core/utils/app_theme.dart';
import 'features/Audit_Report/data/data_sources/audit_report_local_data_source.dart';
import 'features/Audit_Report/data/repositories/audit_report_repository_impl.dart';
import 'features/Audit_Report/domain/usecases/load_or_init_audit_report_usecase.dart';
import 'features/Audit_Report/domain/usecases/save_audit_report_usecase.dart';
import 'features/List_of_questions/data/data_sources/questions_local_data_source.dart';
import 'features/List_of_questions/data/repositories/questions_repository_impl.dart';
import 'features/List_of_questions/domain/usecases/create_or_load_audit_usecase.dart';
import 'features/List_of_questions/domain/usecases/get_user_audits_usecase.dart';
import 'features/List_of_questions/domain/usecases/save_questions_usecase.dart';
import 'features/Selection Page/data/data_sources/selection_local_data_source.dart';
import 'features/Selection Page/data/repositories/selection_repository_impl.dart';
import 'features/Selection Page/domain/usecases/get_departments_with_processes_usecase.dart';
import 'features/Selection Page/presentation/cubit/selection_cubit.dart';
import 'features/Selection Page/presentation/pages/selection_page.dart';
import 'features/Signin/data/data_sources/auth_local_data_source.dart';
import 'features/Signin/data/repositories/auth_repository_impl.dart';
import 'features/Signin/domain/usecases/login_usecase.dart';
import 'features/Signin/presentation/cubit/auth_cubit.dart';
import 'features/Signin/presentation/cubit/auth_state.dart';
import 'features/Signin/presentation/pages/signin_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppDatabase.ensureInitializedForDesktop();

  final db = AppDatabase.instance;
  await db.database;

  final authRepository = AuthRepositoryImpl(AuthLocalDataSourceImpl(db));
  final loginUseCase = LoginUseCase(authRepository);

  final selectionRepository = SelectionRepositoryImpl(
    SelectionLocalDataSourceImpl(db),
  );
  final getDepartmentsUseCase = GetDepartmentsWithProcessesUseCase(
    selectionRepository,
  );

  final questionsRepository = QuestionsRepositoryImpl(
    QuestionsLocalDataSourceImpl(db),
  );
  final createOrLoadAuditUseCase = CreateOrLoadAuditUseCase(
    questionsRepository,
  );
  final saveQuestionsUseCase = SaveQuestionsUseCase(questionsRepository);
  final getUserAuditsUseCase = GetUserAuditsUseCase(questionsRepository);

  final auditReportRepository = AuditReportRepositoryImpl(
    AuditReportLocalDataSourceImpl(db),
  );
  final loadOrInitAuditReportUseCase = LoadOrInitAuditReportUseCase(
    auditReportRepository,
  );
  final saveAuditReportUseCase = SaveAuditReportUseCase(auditReportRepository);

  runApp(
    GizaAuditApp(
      loginUseCase: loginUseCase,
      getDepartmentsUseCase: getDepartmentsUseCase,
      createOrLoadAuditUseCase: createOrLoadAuditUseCase,
      saveQuestionsUseCase: saveQuestionsUseCase,
      getUserAuditsUseCase: getUserAuditsUseCase,
      loadOrInitAuditReportUseCase: loadOrInitAuditReportUseCase,
      saveAuditReportUseCase: saveAuditReportUseCase,
    ),
  );
}

class GizaAuditApp extends StatelessWidget {
  final LoginUseCase loginUseCase;
  final GetDepartmentsWithProcessesUseCase getDepartmentsUseCase;
  final CreateOrLoadAuditUseCase createOrLoadAuditUseCase;
  final SaveQuestionsUseCase saveQuestionsUseCase;
  final GetUserAuditsUseCase getUserAuditsUseCase;
  final LoadOrInitAuditReportUseCase loadOrInitAuditReportUseCase;
  final SaveAuditReportUseCase saveAuditReportUseCase;

  const GizaAuditApp({
    super.key,
    required this.loginUseCase,
    required this.getDepartmentsUseCase,
    required this.createOrLoadAuditUseCase,
    required this.saveQuestionsUseCase,
    required this.getUserAuditsUseCase,
    required this.loadOrInitAuditReportUseCase,
    required this.saveAuditReportUseCase,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(loginUseCase: loginUseCase),
      child: MaterialApp(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.lightTheme,
        home: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return BlocProvider(
                create: (_) =>
                    SelectionCubit(getDepartmentsUseCase: getDepartmentsUseCase)
                      ..loadDepartments(),
                child: SelectionPage(
                  user: state.user,
                  onLogout: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    context.read<AuthCubit>().logout();
                  },
                  createOrLoadAuditUseCase: createOrLoadAuditUseCase,
                  saveQuestionsUseCase: saveQuestionsUseCase,
                  getUserAuditsUseCase: getUserAuditsUseCase,
                  loadOrInitAuditReportUseCase: loadOrInitAuditReportUseCase,
                  saveAuditReportUseCase: saveAuditReportUseCase,
                ),
              );
            }
            return const SigninPage();
          },
        ),
      ),
    );
  }
}
