import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/utils/pdf_actions_helper.dart';
import '../../domain/entities/corrective_action_entity.dart';
import '../cubit/corrective_action_form_cubit.dart';
import '../cubit/corrective_action_form_state.dart';
import 'corrective_action_controllers.dart';
import 'corrective_action_details_section.dart';
import 'corrective_action_followup_section.dart';
import 'corrective_action_header_card.dart';
import 'corrective_action_sources_section.dart';

class CorrectiveActionBody extends StatefulWidget {
  const CorrectiveActionBody({super.key});

  @override
  State<CorrectiveActionBody> createState() => _CorrectiveActionBodyState();
}

class _CorrectiveActionBodyState extends State<CorrectiveActionBody> {
  final _ctrls = CorrectiveActionControllers();

  @override
  void dispose() {
    _ctrls.dispose();
    super.dispose();
  }

  void _push(CorrectiveActionEntity current) => context
      .read<CorrectiveActionFormCubit>()
      .updateRequest(_ctrls.applyTo(current));

  Future<CorrectiveActionFormLoaded?> _saveAndGet() async {
    await context.read<CorrectiveActionFormCubit>().save();
    if (!mounted) return null;
    final st = context.read<CorrectiveActionFormCubit>().state;
    return st is CorrectiveActionFormLoaded ? st : null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CorrectiveActionFormCubit, CorrectiveActionFormState>(
      listener: (context, state) {
        if (state is CorrectiveActionFormLoaded &&
            state.feedbackMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.feedbackMessage!),
              backgroundColor: AppColors.successGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is CorrectiveActionFormLoading ||
            state is CorrectiveActionFormInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is CorrectiveActionFormError) {
          return Center(child: Text(state.message));
        }

        final loaded = state as CorrectiveActionFormLoaded;
        _ctrls.hydrateIfNeeded(loaded.request);

        Future<Uint8List> buildPdf() async {
          final st = await _saveAndGet() ?? loaded;
          return ArabicPdfService.generateCorrectiveActionPdf(
            request: st.request,
          );
        }

        final fileName = 'CAR_${loaded.request.requestNumber}_QSE03_F01.pdf';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopActions(loaded.isSaving, fileName, buildPdf),
                    const SizedBox(height: 14),
                    const CorrectiveActionHeaderCard(
                      title: 'طلب إجراء تصحيحي',
                      subtitle: 'نموذج تسجيل ومتابعة الإجراءات التصحيحية',
                      formCode: 'QSE:03 / F: 01',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ctrls.requestNo,
                            onChanged: (_) => _push(loaded.request),
                            decoration: const InputDecoration(
                              labelText: 'طلب إجراء تصحيحي رقم',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: TextField(
                            controller: _ctrls.requestDate,
                            onChanged: (_) => _push(loaded.request),
                            decoration: const InputDecoration(
                              labelText: 'بتاريخ',
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CorrectiveActionSourcesSection(
                      request: loaded.request,
                      internalNoCtrl: _ctrls.internalNo,
                      complaintsNoCtrl: _ctrls.complaintsNo,
                      mgmtNoCtrl: _ctrls.mgmtNo,
                      onUpdate: (u) => context
                          .read<CorrectiveActionFormCubit>()
                          .updateRequest(u),
                    ),
                    const SizedBox(height: 16),
                    CorrectiveActionDetailsSection(
                      descriptionCtrl: _ctrls.description,
                      requesterNameCtrl: _ctrls.requesterName,
                      requesterSigCtrl: _ctrls.requesterSig,
                      immediateActionCtrl: _ctrls.immediateAction,
                      rootCauseCtrl: _ctrls.rootCause,
                      correctiveTakenCtrl: _ctrls.correctiveTaken,
                      responsibleCtrl: _ctrls.responsiblePerson,
                      responsibleSigCtrl: _ctrls.responsibleSig,
                      expectedDateCtrl: _ctrls.expectedDate,
                      onChanged: () => _push(loaded.request),
                    ),
                    const SizedBox(height: 16),
                    CorrectiveActionFollowupSection(
                      request: loaded.request,
                      followupDate1Ctrl: _ctrls.followupDate1,
                      followupDate2Ctrl: _ctrls.followupDate2,
                      completionDateCtrl: _ctrls.completionDate,
                      followupPersonCtrl: _ctrls.followupPerson,
                      evidenceCtrl: _ctrls.evidence,
                      closingDateCtrl: _ctrls.closingDate,
                      managerSigCtrl: _ctrls.managerSig,
                      onUpdate: (u) => context
                          .read<CorrectiveActionFormCubit>()
                          .updateRequest(u),
                      onTextChanged: () => _push(loaded.request),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopActions(
    bool isSaving,
    String fileName,
    Future<Uint8List> Function() buildPdf,
  ) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('العودة'),
            ),
            const SizedBox(width: 8),
            const Text(
              'طلب إجراء تصحيحي',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: isSaving
                  ? null
                  : () => context.read<CorrectiveActionFormCubit>().save(),
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('حفظ الطلب'),
            ),
            OutlinedButton.icon(
              onPressed: () => PdfActionsHelper.preview(
                context,
                title: 'معاينة طلب إجراء تصحيحي (QSE:03 / F: 01)',
                fileName: fileName,
                buildBytes: buildPdf,
              ),
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('معاينة'),
            ),
            ElevatedButton.icon(
              onPressed: () => PdfActionsHelper.exportWithDialog(
                context,
                suggestedName: fileName,
                buildBytes: buildPdf,
              ),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: const Text('تصدير PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldAccent,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
