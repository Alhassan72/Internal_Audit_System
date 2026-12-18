import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static Database? _database;

  static void ensureInitializedForDesktop() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    ensureInitializedForDesktop();
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    final dbPath = p.join(dir.path, 'giza_internal_audit.db');

    return openDatabase(
      dbPath,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createAuditReportsTable(db);
        }
      },
      onOpen: (db) async {
        await _createAuditReportsTable(db);
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        full_name TEXT NOT NULL,
        role TEXT NOT NULL,
        title TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE processes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        department_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        description TEXT NOT NULL,
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE audits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_number TEXT NOT NULL,
        auditor_id INTEGER NOT NULL,
        auditor_name TEXT NOT NULL,
        department_id INTEGER NOT NULL,
        department_name TEXT NOT NULL,
        process_id INTEGER NOT NULL,
        process_name TEXT NOT NULL,
        process_code TEXT NOT NULL,
        planned_date TEXT NOT NULL,
        actual_date TEXT NOT NULL,
        auditee_name TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE question_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER NOT NULL,
        item_number INTEGER NOT NULL,
        requirement TEXT NOT NULL,
        is_compliant INTEGER,
        physical_evidence TEXT NOT NULL,
        FOREIGN KEY (audit_id) REFERENCES audits(id) ON DELETE CASCADE
      )
    ''');

    await _createAuditReportsTable(db);
    await _seedUsers(db);
    await _seedDepartmentsAndProcesses(db);
  }

  Future<void> _createAuditReportsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS audit_reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER NOT NULL UNIQUE,
        process_name TEXT NOT NULL,
        department_name TEXT NOT NULL,
        audit_team TEXT NOT NULL,
        opening_attendees TEXT NOT NULL,
        closing_attendees TEXT NOT NULL,
        process_owner TEXT NOT NULL,
        process_owner_title TEXT NOT NULL,
        non_conformities_count INTEGER NOT NULL,
        summary TEXT NOT NULL,
        positive_notes TEXT NOT NULL,
        strengths TEXT NOT NULL,
        improvement_opportunities TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (audit_id) REFERENCES audits(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _seedUsers(Database db) async {
    const users = [
      {
        'username': 'ahmed',
        'password': '123',
        'full_name': 'م. أحمد محمود عبد الله',
        'role': 'auditor',
        'title': 'مراجع داخلي',
      },
      {
        'username': 'sara',
        'password': '123',
        'full_name': 'م. سارة حسن إبراهيم',
        'role': 'auditor',
        'title': 'مراجع داخلي',
      },
      {
        'username': 'mohamed',
        'password': '123',
        'full_name': 'م. محمد علي السيد',
        'role': 'auditor',
        'title': 'رئيس فريق المراجعة',
      },
      {
        'username': 'manager',
        'password': '123',
        'full_name': 'أ. خالد عبد الرحمن',
        'role': 'manager',
        'title': 'مدير الجودة والنظم المتكاملة',
      },
    ];

    for (final user in users) {
      await db.insert('users', user);
    }
  }

  Future<void> _seedDepartmentsAndProcesses(Database db) async {
    final seedData = <_DepartmentSeed>[
      _DepartmentSeed(
        name: 'النظم المتكاملة',
        iconKey: 'settings',
        processes: [
          _ProcessSeed('مراقبة الوثائق', 'QSE:04 / P:01', 'مراجعة اعتماد الوثائق، قوائم الإصدار، وضبط النسخ الملغاة.'),
          _ProcessSeed('مراقبة السجلات', 'QSE:04 / P:02', 'التحقق من حفظ السجلات الرسمية، فترات الاستبقاء، وسهولة الاسترجاع.'),
          _ProcessSeed('المراجعات الداخلية', 'QSE:04 / P:03', 'تقييم تنفيذ خطة المراجعة السنوية ومتابعة الإجراءات التصحيحية.'),
          _ProcessSeed('الإجراءات التصحيحية', 'QSE:04 / P:04', 'متابعة حالات عدم المطابقة وتحليل الأسباب الجذرية وفاعلية الإجراءات.'),
          _ProcessSeed('إجراء التطوير والتحسين', 'QSE:04 / P:05', 'مراجعة مبادرات التحسين المستمر وخطط التطوير المعتمدة.'),
          _ProcessSeed('إجراء التعرف على المخاطر والفرص', 'QSE:04 / P:06', 'تقييم سجل المخاطر والفرص وخطط التعامل معها.'),
          _ProcessSeed('إجراء أهداف نظم الجودة والسلامة والبيئة', 'QSE:04 / P:07', 'متابعة مؤشرات الأداء وتحقيق أهداف الجودة والسلامة والبيئة.'),
        ],
      ),
      _DepartmentSeed(
        name: 'الإنتاج',
        iconKey: 'factory',
        processes: [
          _ProcessSeed('إنتاج الغزل', 'PRD:01 / P:01', 'مراجعة مراحل تشغيل خطوط الغزل، معايير التشغيل، وسجلات الورديات.'),
        ],
      ),
      _DepartmentSeed(
        name: 'الموارد البشرية',
        iconKey: 'people',
        processes: [
          _ProcessSeed('الانتقاء والتعيين', 'HR:01 / P:01', 'مراجعة ملفات التعيين، الوصف الوظيفي، واستيفاء مسوغات التعيين.'),
          _ProcessSeed('التدريب', 'HR:02 / P:01', 'التحقق من خطة التدريب السنوية وسجلات الحضور وتقييم الفاعلية.'),
        ],
      ),
      _DepartmentSeed(
        name: 'البيع الخارجي',
        iconKey: 'public',
        processes: [
          _ProcessSeed('خدمة العملاء الخارجية', 'EXP:01 / P:01', 'مراجعة طلبات وعقود التصدير والتواصل مع العملاء الخارجيين.'),
          _ProcessSeed('شكاوى العملاء', 'EXP:02 / P:01', 'متابعة سجل شكاوى العملاء الخارجيين وإجراءات المعالجة.'),
          _ProcessSeed('قياس رضاء العملاء', 'EXP:03 / P:01', 'مراجعة استبيانات وتحليلات قياس رضاء العملاء.'),
          _ProcessSeed('مراقبة المنتجات Regenagri', 'EXP:04 / P:01', 'التحقق من التتبع ومتطلبات شهادة Regenagri.'),
          _ProcessSeed('مراقبة المنتجات من القطن العضوي', 'EXP:05 / P:01', 'مراجعة فصل وتداول وتتبع منتجات القطن العضوي.'),
          _ProcessSeed('مبادرة القطن الأفضل', 'EXP:06 / P:01', 'التحقق من سجلات ومتطلبات مبادرة القطن الأفضل (BCI).'),
        ],
      ),
      _DepartmentSeed(
        name: 'البيع الداخلي',
        iconKey: 'storefront',
        processes: [
          _ProcessSeed('خدمة العملاء الداخلية', 'LOC:01 / P:01', 'مراجعة أوامر البيع الداخلي ومتابعة تسليمات العملاء.'),
          _ProcessSeed('شكاوى العملاء', 'LOC:02 / P:01', 'متابعة شكاوى عملاء السوق المحلي وسرعة الاستجابة لها.'),
        ],
      ),
      _DepartmentSeed(
        name: 'تخطيط الغزل',
        iconKey: 'calendar',
        processes: [
          _ProcessSeed('تخطيط الإنتاج الغزل', 'PLN:01 / P:01', 'مراجعة جداول تشغيل الغزل ومطابقة الخطط مع الطاقة الإنتاجية.'),
        ],
      ),
      _DepartmentSeed(
        name: 'الصيانة',
        iconKey: 'build',
        processes: [
          _ProcessSeed('الصيانة والإصلاح للغزل', 'MNT:01 / P:01', 'التحقق من خطط الصيانة الوقائية وأوامر الإصلاح لماكينات الغزل.'),
        ],
      ),
      _DepartmentSeed(
        name: 'المخازن',
        iconKey: 'warehouse',
        processes: [
          _ProcessSeed('تعليمات : مخزن الوارد', 'STR:01 / P:01', 'مراجعة إجراءات الفحص والاستلام والتخزين بمخزن الوارد.'),
          _ProcessSeed('مخزن قطع الغيار', 'STR:02 / P:01', 'التحقق من أرصدة قطع الغيار وأذون الصرف والترتيب.'),
          _ProcessSeed('مخزن الإنتاج التام غزل', 'STR:03 / P:01', 'مراجعة تخزين وتمييز وتسليم الإنتاج التام للغزل.'),
          _ProcessSeed('مخزن مستلزمات إنتاج غزل', 'STR:04 / P:01', 'التحقق من حفظ وصرف مستلزمات إنتاج الغزل.'),
          _ProcessSeed('مخزن الأقمشة', 'STR:05 / P:01', 'مراجعة بطاقات التمييز وظروف التخزين بمخزن الأقمشة.'),
          _ProcessSeed('مخزن إنتاج تام ملابس', 'STR:06 / P:01', 'التحقق من التعبئة والفرز والتخزين للمنتج التام ملابس.'),
          _ProcessSeed('شونة القطن', 'STR:07 / P:01', 'مراجعة اشتراطات السلامة والتخزين والتمييز بشونة القطن.'),
          _ProcessSeed('شونة المخلفات', 'STR:08 / P:01', 'التحقق من فصل المخلفات وسجلات التخلص الآمن والبيع.'),
          _ProcessSeed('مخزن مستلزمات إنتاج الحياكات', 'STR:09 / P:01', 'مراجعة استلام وصرف مستلزمات إنتاج الحياكات.'),
        ],
      ),
      _DepartmentSeed(
        name: 'المشتريات',
        iconKey: 'shopping',
        processes: [
          _ProcessSeed('المشتريات المحلية', 'PUR:01 / P:01', 'مراجعة طلبات الشراء وأوامر التوريد المحلية.'),
          _ProcessSeed('تقييم الموردين', 'PUR:02 / P:01', 'التحقق من قوائم الموردين المعتمدين وتقييم أدائهم الدوري.'),
        ],
      ),
      _DepartmentSeed(
        name: 'الجودة',
        iconKey: 'verified',
        processes: [
          _ProcessSeed('جودة الغزل', 'QC:01 / P:01', 'مراجعة نتائج اختبارات المعمل وفحص جودة الغزل.'),
          _ProcessSeed('مراقبة المنتجات الغير مطابقة', 'QC:02 / P:01', 'التحقق من عزل وتمييز والتصرف في المنتجات غير المطابقة.'),
          _ProcessSeed('التتبع', 'QC:03 / P:01', 'اختبار فاعلية نظام التتبع للخامات والمنتجات النهائية.'),
        ],
      ),
      _DepartmentSeed(
        name: 'الاستيراد والتصدير',
        iconKey: 'shipping',
        processes: [
          _ProcessSeed('الاستيراد والتصدير', 'IMP:01 / P:01', 'مراجعة ملفات الشحن والتخليص الجمركي والمستندات الرسمية.'),
        ],
      ),
      _DepartmentSeed(
        name: 'السلامة والبيئة',
        iconKey: 'health',
        processes: [
          _ProcessSeed('السلامة والصحة المهنية - البيئة', 'HSE:01 / P:01', 'فحص اشتراطات السلامة المهنية، مهمات الوقاية، والالتزام البيئي.'),
        ],
      ),
      _DepartmentSeed(
        name: 'جودة الحياكات',
        iconKey: 'checkroom',
        processes: [
          _ProcessSeed('جودة الملابس', 'GQC:01 / P:01', 'مراجعة تقارير الفحص المرحلي والنهائي لجودة الملابس.'),
          _ProcessSeed('فرز القص', 'GQC:02 / P:01', 'التحقق من مطابقة أجزاء القص واستبعاد القطع المعيبة.'),
          _ProcessSeed('إجراءات التشغيل القياسية لتخفيف اجهاد الاقمشة', 'GQC:03 / P:01', 'مراجعة زمن وشروط إراحة الأقمشة قبل القص.'),
        ],
      ),
      _DepartmentSeed(
        name: 'تخطيط الحياكات',
        iconKey: 'event',
        processes: [
          _ProcessSeed('تخطيط الملابس', 'GPL:01 / P:01', 'مراجعة خطط تحميل خطوط الحياكة ومواعيد التسليم.'),
        ],
      ),
      _DepartmentSeed(
        name: 'صيانة الحياكات',
        iconKey: 'handyman',
        processes: [
          _ProcessSeed('صيانة الملابس', 'GMN:01 / P:01', 'التحقق من الصيانة الوقائية لماكينات الحياكة وسجلات الأعطال.'),
          _ProcessSeed('التحكم في الابر والادوات المعدنية', 'GMN:02 / P:01', 'مراجعة سجلات استبدال الإبر المكسورة وضبط الأدوات المعدنية.'),
        ],
      ),
      _DepartmentSeed(
        name: 'انتاج الحياكات',
        iconKey: 'precision',
        processes: [
          _ProcessSeed('انتاج الملابس', 'GPR:01 / P:01', 'مراجعة كفاءة خطوط الإنتاج وتدفق العمل بورش الحياكة.'),
        ],
      ),
      _DepartmentSeed(
        name: 'الإدارة الهندسية',
        iconKey: 'engineering',
        processes: [
          _ProcessSeed('الورش الفنية: صيانة السيارات والكلارك', 'ENG:01 / P:01', 'مراجعة سجلات صيانة وفحص السيارات والكلارك.'),
          _ProcessSeed('الترطيب', 'ENG:02 / P:01', 'التحقق من تشغيل وصيانة محطات الترطيب ونسب الرطوبة.'),
          _ProcessSeed('الضواغط', 'ENG:03 / P:01', 'مراجعة كفاءة وتشغيل ضواغط الهواء وسجلات الفحص.'),
          _ProcessSeed('المكابس', 'ENG:04 / P:01', 'التحقق من صيانة ومعايير أمان المكابس.'),
          _ProcessSeed('التكييف', 'ENG:05 / P:01', 'مراجعة صيانة وحدات التكييف والتحكم الحراري.'),
          _ProcessSeed('السباكة', 'ENG:06 / P:01', 'التحقق من أعمال الصيانة الصحية وشبكات المياه.'),
          _ProcessSeed('المعايرة والتحقق', 'ENG:07 / P:01', 'مراجعة خطة المعايرة وشهادات معايرة أجهزة القياس.'),
        ],
      ),
      _DepartmentSeed(
        name: 'الأمن',
        iconKey: 'security',
        processes: [
          _ProcessSeed('الأمن الإداري', 'SEC:01 / P:01', 'مراجعة دفاتر البوابات، تصاريح الدخول، وإجراءات التأمين.'),
        ],
      ),
      _DepartmentSeed(
        name: 'الحركة',
        iconKey: 'directions_car',
        processes: [
          _ProcessSeed('الحركة', 'TRN:01 / P:01', 'التحقق من خطوط السير، أوامر التشغيل، ورخص السائقين.'),
        ],
      ),
      _DepartmentSeed(
        name: 'القص المركزي',
        iconKey: 'content_cut',
        processes: [
          _ProcessSeed('القص المركزي للحياكات', 'CUT:01 / P:01', 'مراجعة أوامر القص، الباترونات، وسجلات الهالك.'),
        ],
      ),
      _DepartmentSeed(
        name: 'هندسية ، كهرباء ، حركة ، سلامة',
        iconKey: 'cleaning',
        processes: [
          _ProcessSeed('إجراء النظافة', 'GEN:01 / P:01', 'التحقق من تنفيذ خطط النظافة والترتيب في المواقع المشتركة.'),
        ],
      ),
    ];

    for (final dept in seedData) {
      final deptId = await db.insert('departments', {
        'name': dept.name,
        'icon_key': dept.iconKey,
      });

      for (final proc in dept.processes) {
        await db.insert('processes', {
          'department_id': deptId,
          'name': proc.name,
          'code': proc.code,
          'description': proc.description,
        });
      }
    }
  }
}

class _DepartmentSeed {
  final String name;
  final String iconKey;
  final List<_ProcessSeed> processes;

  const _DepartmentSeed({
    required this.name,
    required this.iconKey,
    required this.processes,
  });
}

class _ProcessSeed {
  final String name;
  final String code;
  final String description;

  const _ProcessSeed(this.name, this.code, this.description);
}
