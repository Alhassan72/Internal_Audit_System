import 'package:flutter/material.dart';
import '../../../../core/utils/app_theme.dart';
import '../../domain/entities/question_item_entity.dart';

class QuestionsTableCard extends StatelessWidget {
  final List<QuestionItemEntity> items;
  final VoidCallback onAddItem;
  final void Function(int index, QuestionItemEntity updated) onUpdateItem;
  final ValueChanged<int> onRemoveItem;

  const QuestionsTableCard({
    super.key,
    required this.items,
    required this.onAddItem,
    required this.onUpdateItem,
    required this.onRemoveItem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'جدول بنود المراجعة',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '${items.length} بنود',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: onAddItem,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('إضافة بند'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 760) {
                return _buildCompactCards();
              }
              return _buildDesktopTable();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderStrong),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: const Color(0xFFF3F4F6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              children: const [
                SizedBox(
                  width: 68,
                  child: Text(
                    'رقم البند',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    'المتطلبات',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 195,
                  child: Text(
                    'المطابقة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'الدليل المادي',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 64,
                  child: Text(
                    'إجراءات',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'لا توجد بنود بعد. اضغط على "إضافة بند" لبدء التسجيل.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          for (var i = 0; i < items.length; i++)
            _QuestionDesktopRow(
              key: ValueKey('row_${items[i].itemNumber}_${items[i].id ?? i}'),
              index: i,
              item: items[i],
              onUpdate: (updated) => onUpdateItem(i, updated),
              onDelete: () => onRemoveItem(i),
            ),
        ],
      ),
    );
  }

  Widget _buildCompactCards() {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text(
            'لا توجد بنود بعد. اضغط على "إضافة بند" لبدء التسجيل.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _QuestionCompactCard(
            key: ValueKey('card_${items[i].itemNumber}_${items[i].id ?? i}'),
            item: items[i],
            onUpdate: (updated) => onUpdateItem(i, updated),
            onDelete: () => onRemoveItem(i),
          ),
      ],
    );
  }
}

class _QuestionDesktopRow extends StatefulWidget {
  final int index;
  final QuestionItemEntity item;
  final ValueChanged<QuestionItemEntity> onUpdate;
  final VoidCallback onDelete;

  const _QuestionDesktopRow({
    super.key,
    required this.index,
    required this.item,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<_QuestionDesktopRow> createState() => _QuestionDesktopRowState();
}

class _QuestionDesktopRowState extends State<_QuestionDesktopRow> {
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
  void didUpdateWidget(covariant _QuestionDesktopRow oldWidget) {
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
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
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
                onChanged: (value) {
                  widget.onUpdate(widget.item.copyWith(requirement: value));
                },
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
            child: _ComplianceToggleRow(
              isCompliant: widget.item.isCompliant,
              onSelect: (value) {
                if (widget.item.isCompliant == value) {
                  widget.onUpdate(widget.item.copyWith(clearCompliance: true));
                } else {
                  widget.onUpdate(widget.item.copyWith(isCompliant: value));
                }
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
                onChanged: (value) {
                  widget.onUpdate(
                    widget.item.copyWith(physicalEvidence: value),
                  );
                },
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

class _QuestionCompactCard extends StatefulWidget {
  final QuestionItemEntity item;
  final ValueChanged<QuestionItemEntity> onUpdate;
  final VoidCallback onDelete;

  const _QuestionCompactCard({
    super.key,
    required this.item,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<_QuestionCompactCard> createState() => _QuestionCompactCardState();
}

class _QuestionCompactCardState extends State<_QuestionCompactCard> {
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
            onChanged: (v) => widget.onUpdate(widget.item.copyWith(requirement: v)),
            decoration: const InputDecoration(
              labelText: 'المتطلبات',
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          _ComplianceToggleRow(
            isCompliant: widget.item.isCompliant,
            onSelect: (value) {
              if (widget.item.isCompliant == value) {
                widget.onUpdate(widget.item.copyWith(clearCompliance: true));
              } else {
                widget.onUpdate(widget.item.copyWith(isCompliant: value));
              }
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

class _ComplianceToggleRow extends StatelessWidget {
  final bool? isCompliant;
  final ValueChanged<bool> onSelect;

  const _ComplianceToggleRow({
    required this.isCompliant,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final compliantSelected = isCompliant == true;
    final nonCompliantSelected = isCompliant == false;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ToggleChip(
          label: 'مطابق ✓',
          selected: compliantSelected,
          activeColor: AppColors.successGreen,
          onTap: () => onSelect(true),
        ),
        const SizedBox(width: 6),
        _ToggleChip(
          label: 'غير مطابق ✗',
          selected: nonCompliantSelected,
          activeColor: AppColors.dangerRed,
          onTap: () => onSelect(false),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? activeColor : const Color(0xFFECEFF3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? activeColor : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
