import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/manager_dashboard_cubit.dart';

class AddUserDialog extends StatefulWidget {
  const AddUserDialog({super.key});

  static Future<void> show(BuildContext context) {
    final cubit = context.read<ManagerDashboardCubit>();
    return showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const AddUserDialog(),
      ),
    );
  }

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _fullNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _titleCtrl = TextEditingController(text: 'مراجع داخلي');
  String _role = 'auditor';

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('إضافة مستخدم جديد'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _fullNameCtrl,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _usernameCtrl,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'اسم المستخدم (للدخول)',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordCtrl,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'كلمة المرور',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'المسمى الوظيفي',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _role,
              decoration: const InputDecoration(
                labelText: 'الصلاحية',
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(value: 'auditor', child: Text('مراجع')),
                DropdownMenuItem(value: 'manager', child: Text('مدير')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _role = v);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_fullNameCtrl.text.trim().isEmpty ||
                _usernameCtrl.text.trim().isEmpty ||
                _passwordCtrl.text.trim().isEmpty) {
              return;
            }
            context.read<ManagerDashboardCubit>().addUser(
                  username: _usernameCtrl.text,
                  password: _passwordCtrl.text,
                  fullName: _fullNameCtrl.text,
                  role: _role,
                  title: _titleCtrl.text,
                );
            Navigator.of(context).pop();
          },
          child: const Text('حفظ ومزامنة'),
        ),
      ],
    );
  }
}
