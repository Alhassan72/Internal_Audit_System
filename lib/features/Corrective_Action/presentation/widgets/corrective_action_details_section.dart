import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

class CorrectiveActionDetailsSection extends StatelessWidget {
  final TextEditingController descriptionCtrl;
  final TextEditingController requesterNameCtrl;
  final TextEditingController requesterSigCtrl;
  final TextEditingController immediateActionCtrl;
  final TextEditingController rootCauseCtrl;
  final TextEditingController correctiveTakenCtrl;
  final TextEditingController responsibleCtrl;
  final TextEditingController responsibleSigCtrl;
  final TextEditingController expectedDateCtrl;
  final VoidCallback onChanged;

  const CorrectiveActionDetailsSection({
    super.key,
    required this.descriptionCtrl,
    required this.requesterNameCtrl,
    required this.requesterSigCtrl,
    required this.immediateActionCtrl,
    required this.rootCauseCtrl,
    required this.correctiveTakenCtrl,
    required this.responsibleCtrl,
    required this.responsibleSigCtrl,
    required this.expectedDateCtrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('2- شرح حالة عدم المطابقة:'),
        const SizedBox(height: 6),
        TextField(
          controller: descriptionCtrl,
          minLines: 3,
          maxLines: null,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(
            hintText: 'اكتب شرح حالة عدم المطابقة...',
          ),
        ),
        const SizedBox(height: 10),
        _responsiveRow([
          _field('إسم صاحب الطلب:', requesterNameCtrl),
          _field('التوقيع:', requesterSigCtrl),
        ]),
        const SizedBox(height: 18),
        _sectionTitle('3- إجراء لحظى :'),
        const SizedBox(height: 6),
        TextField(
          controller: immediateActionCtrl,
          minLines: 2,
          maxLines: null,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(
            hintText: 'أدخل الإجراء اللحظي المتخذ...',
          ),
        ),
        const SizedBox(height: 12),
        _sectionTitle('السبب الجذرى للمشكلة:'),
        const SizedBox(height: 6),
        TextField(
          controller: rootCauseCtrl,
          minLines: 2,
          maxLines: null,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(
            hintText: 'أدخل السبب الجذري للمشكلة...',
          ),
        ),
        const SizedBox(height: 18),
        _sectionTitle(
          '4- الإجراء التصحيحي المتخذ لمنع حصول المشكلة مرة أخرى:',
        ),
        const SizedBox(height: 6),
        TextField(
          controller: correctiveTakenCtrl,
          minLines: 3,
          maxLines: null,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(
            hintText: 'أدخل الإجراء التصحيحي المتخذ...',
          ),
        ),
        const SizedBox(height: 10),
        _responsiveRow([
          _field('الشخص المسئول عن اتخاذ الإجراء:', responsibleCtrl),
          _field('التوقيع:', responsibleSigCtrl),
          _field('التاريخ المتوقع للتنفيذ:', expectedDateCtrl, hint: 'YYYY/MM/DD'),
        ]),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryMaroon,
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {String? hint}) {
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
          onChanged: (_) => onChanged(),
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _responsiveRow(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) const SizedBox(height: 10),
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              Expanded(child: children[i]),
              if (i < children.length - 1) const SizedBox(width: 12),
            ],
          ],
        );
      },
    );
  }
}
