import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../sync/server_sync_service.dart';
import '../utils/app_theme.dart';

class ServerSettingsDialog extends StatefulWidget {
  final ServerSyncService syncService;

  const ServerSettingsDialog({super.key, required this.syncService});

  static Future<void> show(
    BuildContext context, {
    required ServerSyncService syncService,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ServerSettingsDialog(syncService: syncService),
    );
  }

  @override
  State<ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<ServerSettingsDialog> {
  final _pathCtrl = TextEditingController();
  bool _loading = true;
  bool _busy = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _loadCurrent();
  }

  Future<void> _loadCurrent() async {
    final path = await widget.syncService.getServerPath();
    if (!mounted) return;
    setState(() {
      _pathCtrl.text = path;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _pathCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFolder() async {
    final dir = await getDirectoryPath(confirmButtonText: 'اختيار المجلد');
    if (dir != null && mounted) {
      _pathCtrl.text = dir;
    }
  }

  Future<void> _saveAndSync() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    final path = _pathCtrl.text.trim();
    if (path.isEmpty) {
      setState(() {
        _busy = false;
        _isError = true;
        _statusMessage = 'يرجى إدخال مسار المجلد المشترك';
      });
      return;
    }

    await widget.syncService.setServerPath(path);
    final ok = await widget.syncService.testConnection(path);
    if (ok) {
      await widget.syncService.syncPendingAudits();
      await widget.syncService.pullConfigFromServer();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _isError = !ok;
      _statusMessage = ok
          ? 'تم الاتصال بمجلد السيرفر ومزامنة البيانات بنجاح'
          : 'تعذر الوصول للمسار المحدد. تأكد من الاتصال بالشبكة أو صلاحيات المجلد.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('إعدادات مسار السيرفر والمزامنة'),
      content: SizedBox(
        width: 520,
        child: _loading
            ? const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'حدد مسار المجلد المشترك على السيرفر (مثال: \\\\Server\\GizaAudits أو مجلد محلي للتجربة):',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _pathCtrl,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'مسار السيرفر',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _pickFolder,
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: const Text('استعراض'),
                      ),
                    ],
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _isError
                            ? AppColors.dangerRedBg
                            : AppColors.successGreenBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _isError
                              ? AppColors.dangerRed
                              : AppColors.successGreen,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
        ElevatedButton.icon(
          onPressed: _busy ? null : _saveAndSync,
          icon: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.sync, size: 18),
          label: const Text('حفظ ومزامنة الآن'),
        ),
      ],
    );
  }
}
