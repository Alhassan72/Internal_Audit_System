import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../domain/entities/corrective_action_entity.dart';

class CorrectiveActionFollowupSection extends StatelessWidget {
  final CorrectiveActionEntity request;
  final TextEditingController followupDate1Ctrl;
  final TextEditingController followupDate2Ctrl;
  final TextEditingController completionDateCtrl;
  final TextEditingController followupPersonCtrl;
  final TextEditingController evidenceCtrl;
  final TextEditingController closingDateCtrl;
  final TextEditingController managerSigCtrl;
  final ValueChanged<CorrectiveActionEntity> onUpdate;
  final VoidCallback onTextChanged;

  const CorrectiveActionFollowupSection({
    super.key,
    required this.request,
    required this.followupDate1Ctrl,
    required this.followupDate2Ctrl,
    required this.completionDateCtrl,
    required this.followupPersonCtrl,
    required this.evidenceCtrl,
    required this.closingDateCtrl,
    required this.managerSigCtrl,
    required this.onUpdate,
    required this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title('5- متابعة الإجراء التصحيحي:'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _field('بتاريخ (المتابعة الأولى):', followupDate1Ctrl),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field('بتاريخ (المتابعة الثانية):', followupDate2Ctrl),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          children: [
            _radioOption(
              selected: request.followupStatus == 'effective',
              label: 'إنتهى وفعال ومرضى.',
              onTap: () => onUpdate(request.copyWith(followupStatus: 'effective')),
            ),
            _radioOption(
              selected: request.followupStatus == 'not_effective',
              label: 'لم ينتهى وغير مرضى.',
              onTap: () =>
                  onUpdate(request.copyWith(followupStatus: 'not_effective')),
            ),
            _radioOption(
              selected: request.followupStatus == 'needs_new',
              label: 'يحتاج اجراء جديد.',
              onTap: () => onUpdate(request.copyWith(followupStatus: 'needs_new')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _field('تاريخ الإنتهاء من الاجراء:', completionDateCtrl),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field('الشخص المسئول عن المتابعة:', followupPersonCtrl),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _title('6- دليل (أدلة) التأكد من الحل :'),
        const SizedBox(height: 6),
        TextField(
          controller: evidenceCtrl,
          minLines: 2,
          maxLines: null,
          onChanged: (_) => onTextChanged(),
          decoration: const InputDecoration(
            hintText: 'أدخل دليل أو أدلة التأكد من الحل...',
          ),
        ),
        const SizedBox(height: 16),
        _title('7- رأى مدير النظم المتكاملة:'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 16,
          children: [
            _radioOption(
              selected: request.managerOpinion == 'approved',
              label: 'موافق',
              onTap: () => onUpdate(request.copyWith(managerOpinion: 'approved')),
            ),
            _radioOption(
              selected: request.managerOpinion == 'rejected',
              label: 'غير موافق',
              onTap: () => onUpdate(request.copyWith(managerOpinion: 'rejected')),
            ),
            _radioOption(
              selected: request.managerOpinion == 'new_action',
              label: 'إجراء جديد',
              onTap: () =>
                  onUpdate(request.copyWith(managerOpinion: 'new_action')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _field('تاريخ الإغلاق:', closingDateCtrl)),
            const SizedBox(width: 12),
            Expanded(
              child: _field('توقيع مدير النظم المتكاملة:', managerSigCtrl),
            ),
          ],
        ),
      ],
    );
  }

  Widget _title(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryMaroon,
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          onChanged: (_) => onTextChanged(),
          style: const TextStyle(fontSize: 13),
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }

  Widget _radioOption({
    required bool selected,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_box : Icons.check_box_outline_blank,
              size: 20,
              color: selected ? AppColors.primaryMaroon : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
