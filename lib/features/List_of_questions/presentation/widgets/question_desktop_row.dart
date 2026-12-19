import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../domain/entities/question_item_entity.dart';
import 'compliance_toggle_row.dart';

class QuestionDesktopRow extends StatefulWidget {
  final QuestionItemEntity item;
  final ValueChanged<QuestionItemEntity> onUpdate;
  final VoidCallback onDelete;

  const QuestionDesktopRow({
    super.key,
    required this.item,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<QuestionDesktopRow> createState() => _QuestionDesktopRowState();
}

class _QuestionDesktopRowState extends State<QuestionDesktopRow> {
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
  void didUpdateWidget(covariant QuestionDesktopRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.requirement != widget.item.requirement &&
        _reqController.text != widget.item.requirement) {
      _reqController.text = widget.item.requirement;
    }
    if (oldWidget.item.physicalEvidence != widget.item.physicalEvidence &&
        _evidenceController.text != widget.item.physicalEvidence) {
      _evidenceController.text = widget.item.physicalEvidence;
    }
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
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 68,
            child: Text(
              '${widget.item.itemNumber}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: TextField(
                controller: _reqController,
                maxLines: null,
                onChanged: (v) =>
                    widget.onUpdate(widget.item.copyWith(requirement: v)),
                style: const TextStyle(fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'أدخل البند / المتطلب...',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 195,
            child: ComplianceToggleRow(
              isCompliant: widget.item.isCompliant,
              onSelect: (value) {
                widget.onUpdate(
                  widget.item.isCompliant == value
                      ? widget.item.copyWith(clearCompliance: true)
                      : widget.item.copyWith(isCompliant: value),
                );
              },
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: TextField(
                controller: _evidenceController,
                maxLines: null,
                onChanged: (v) => widget.onUpdate(
                  widget.item.copyWith(physicalEvidence: v),
                ),
                style: const TextStyle(fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'أدخل الدليل المادي...',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 64,
            child: IconButton(
              onPressed: widget.onDelete,
              tooltip: 'حذف البند',
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.dangerRed,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
