import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../domain/entities/question_item_entity.dart';
import 'compliance_toggle_row.dart';

class QuestionCompactCard extends StatefulWidget {
  final QuestionItemEntity item;
  final ValueChanged<QuestionItemEntity> onUpdate;
  final VoidCallback onDelete;

  const QuestionCompactCard({
    super.key,
    required this.item,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<QuestionCompactCard> createState() => _QuestionCompactCardState();
}

class _QuestionCompactCardState extends State<QuestionCompactCard> {
  late final TextEditingController _reqController;
  late final TextEditingController _evidenceController;

  @override
  void initState() {
    super.initState();
    _reqController = TextEditingController(text: widget.item.requirement);
    _evidenceController =
        TextEditingController(text: widget.item.physicalEvidence);
  }

  @override
  void dispose() {
    _reqController.dispose();
    _evidenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'البند رقم ${widget.item.itemNumber}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryMaroon,
                ),
              ),
              IconButton(
                onPressed: widget.onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.dangerRed,
                  size: 20,
                ),
              ),
            ],
          ),
          TextField(
            controller: _reqController,
            maxLines: null,
            onChanged: (v) =>
                widget.onUpdate(widget.item.copyWith(requirement: v)),
            decoration: const InputDecoration(
              labelText: 'المتطلبات',
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          ComplianceToggleRow(
            isCompliant: widget.item.isCompliant,
            onSelect: (value) {
              widget.onUpdate(
                widget.item.isCompliant == value
                    ? widget.item.copyWith(clearCompliance: true)
                    : widget.item.copyWith(isCompliant: value),
              );
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _evidenceController,
            maxLines: null,
            onChanged: (v) =>
                widget.onUpdate(widget.item.copyWith(physicalEvidence: v)),
            decoration: const InputDecoration(
              labelText: 'الدليل المادي',
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}
