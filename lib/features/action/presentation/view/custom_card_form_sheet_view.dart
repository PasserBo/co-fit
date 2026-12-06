import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../domain/entity/card_amount.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/action_type.dart';
import '../../domain/entity/card_intensity.dart';
import '../../provider/custom_card_providers.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../avatar/presentation/motion_names.dart';
import '../../../avatar/presentation/renderer/motion_clip_library.dart';
import '../../../avatar/presentation/widget/motion_preview_figure.dart';
import '../../usecase/create_custom_card_usecase.dart';
import '../action_template_usecase_provider.dart';
import '../card_prescription_text.dart';
import '../widget/action_type_style.dart';
import '../widget/card_face_preview.dart';
import '../widget/motion_picker_sheet.dart';

/// 创建/编辑自建卡 sheet(#16a):
/// 顶部实时卡面预览(选类型即换色条/图标底);
/// 字段:名称(1–20,计数)/ 类型四选一 / 动作(P2,按类型原型为默认)/
/// 时长档位 + 自定义 / 强度标签可选。
class CustomCardFormSheetView extends ConsumerStatefulWidget {
  const CustomCardFormSheetView({this.editing, super.key});

  /// 非 null = 编辑模式(仅自建卡,#16b 入口)。
  final ActionTemplateCard? editing;

  static Future<bool?> show(
    BuildContext context, {
    ActionTemplateCard? editing,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // 表单长到占满屏幕时,上方遮罩点不到、表单里的下滑被滚动吃掉:
      // 留一个能拖的把手,标题旁再放关闭按钮。
      showDragHandle: true,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => CustomCardFormSheetView(editing: editing),
    );
  }

  @override
  ConsumerState<CustomCardFormSheetView> createState() =>
      _CustomCardFormSheetViewState();
}

class _CustomCardFormSheetViewState
    extends ConsumerState<CustomCardFormSheetView> {
  static const _durationPresets = [30, 45, 60, 90, 120];

  late final TextEditingController _nameController = TextEditingController(
    text: widget.editing?.name ?? '',
  );
  late final TextEditingController _customDurationController =
      TextEditingController();

  late ActionType _type = widget.editing?.type ?? ActionType.strength;
  late String? _motionId = widget.editing?.motionId;
  late int? _presetDurationSec = widget.editing == null
      ? _durationPresets.first
      : (_durationPresets.contains(widget.editing!.defaultDurationSec)
            ? widget.editing!.defaultDurationSec
            : null);

  /// 强度:存进卡片的值([CardIntensity] 或卡上原有的别的标签),不是显示文字。
  late String? _intensity = widget.editing?.intensityLabel.isNotEmpty == true
      ? widget.editing!.intensityLabel
      : null;

  /// 卡上的量(可选、可多选):种类 key → 这一项。
  late final Map<String, CardAmount> _amounts = {
    for (final amount in widget.editing?.amounts ?? const <CardAmount>[])
      amount.kind: amount,
  };
  bool _isSubmitting = false;
  bool _saveFailed = false;

  /// 按种类清单的顺序;清单里没有的(以后删掉的种类)排在后面,不丢。
  List<CardAmount> get _amountList => [
    for (final kind in CardAmountKind.all) ?_amounts[kind.key],
    for (final amount in _amounts.values)
      if (CardAmountKind.byKey(amount.kind) == null) amount,
  ];

  Map<String, dynamic> get _baseline =>
      CardAmount.baseline(label: _intensity, amounts: _amountList);

  /// 点一个种类:没选 → 输入数值;已选 → 去掉。
  Future<void> _toggleAmount(CardAmountKind kind) async {
    if (_amounts.containsKey(kind.key)) {
      setState(() => _amounts.remove(kind.key));
      return;
    }
    final l10n = context.l10n;
    final typed = await showCoFitTextInputSheet(
      context,
      title: cardAmountKindName(l10n, kind.key),
      label: cardAmountInputLabel(l10n, kind),
      confirmLabel: l10n.actionCardFormAmountConfirm,
      maxLength: 7,
      validator: (value) => CardAmount.tryParseValue(value) == null
          ? l10n.actionCardFormAmountInvalid
          : null,
    );
    final parsed = typed == null ? null : CardAmount.tryParseValue(typed);
    if (parsed != null && mounted) {
      setState(() => _amounts[kind.key] = CardAmount.of(kind, parsed));
    }
  }

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null && _presetDurationSec == null) {
      _customDurationController.text = '${editing.defaultDurationSec}';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customDurationController.dispose();
    super.dispose();
  }

  String get _trimmedName => _nameController.text.trim();

  bool get _isNameValid =>
      _trimmedName.isNotEmpty &&
      _trimmedName.length <= CreateCustomCardUsecase.nameMaxLength;

  bool get _isCustomDuration => _presetDurationSec == null;

  int get _durationSec {
    if (!_isCustomDuration) {
      return _presetDurationSec!;
    }
    return int.tryParse(_customDurationController.text.trim()) ?? 0;
  }

  bool get _canSubmit => _isNameValid && _durationSec > 0 && !_isSubmitting;

  String get _motionLabel => _motionId == null
      ? context.l10n.actionCardFormMotionTypeDefault(
          _type.labelOf(context.l10n),
        )
      : (motionDisplayName(context.l10n, _motionId) ?? _motionId!);

  void _selectType(ActionType type) {
    setState(() {
      _type = type;
      // 动作不属于新类型 → 退回该类型原型
      if (_motionId != null && MotionClipLibrary.typeOf[_motionId] != type) {
        _motionId = null;
      }
    });
  }

  Future<void> _pickMotion() async {
    final picked = await MotionPickerSheet.show(
      context,
      type: _type,
      selected: _motionId,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _motionId = picked == MotionPickerSheet.useTypeDefault ? null : picked;
    });
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _saveFailed = false;
    });
    try {
      final editing = widget.editing;
      if (editing == null) {
        await ref
            .read(createCustomCardUsecaseProvider)
            .execute(
              name: _trimmedName,
              rawType: _type.name,
              durationSec: _durationSec,
              intensityBaseline: _baseline,
              motionId: _motionId,
            );
      } else {
        await ref
            .read(updateCustomCardUsecaseProvider)
            .execute(
              card: editing,
              name: _trimmedName,
              rawType: _type.name,
              durationSec: _durationSec,
              intensityBaseline: _baseline,
              motionId: _motionId,
            );
      }
      ref.invalidate(templateCardsProvider);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _saveFailed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final isEditing = widget.editing != null;
    final l10n = context.l10n;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: CoFitDimens.spacingLg,
          right: CoFitDimens.spacingLg,
          bottom:
              CoFitDimens.spacingLg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  // 和右边的关闭按钮同宽,标题保持居中。
                  const SizedBox(width: CoFitDimens.sizeMinTapTarget),
                  Expanded(
                    child: Text(
                      isEditing ? l10n.actionCardEdit : l10n.actionCardCreate,
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: CoFitFontWeights.heading,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('custom_card_form_close'),
                    tooltip: l10n.commonClose,
                    constraints: const BoxConstraints.tightFor(
                      width: CoFitDimens.sizeMinTapTarget,
                      height: CoFitDimens.sizeMinTapTarget,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: CoFitDimens.spacingMd),
              Center(
                child: CardFacePreview(
                  name: _trimmedName,
                  type: _type,
                  durationSec: _durationSec,
                  motionId: _motionId,
                  intensityLabel: _intensity,
                  amountsText: cardAmountsText(l10n, _amountList),
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingLg),
              _FieldLabel(l10n.actionCardFormName),
              TextField(
                controller: _nameController,
                enabled: !_isSubmitting,
                maxLength: CreateCustomCardUsecase.nameMaxLength,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.actionCardFormNameHint,
                  enabledBorder:
                      !_isNameValid && _nameController.text.isNotEmpty
                      ? OutlineInputBorder(
                          borderSide: BorderSide(
                            color: colors.statusDanger,
                            width: CoFitDimens.borderWidthHairline,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingMd),
              _FieldLabel(l10n.actionCardFormType),
              Row(
                spacing: CoFitDimens.spacingSm,
                children: [
                  for (final type in ActionType.values)
                    Expanded(
                      child: _TypeChip(
                        type: type,
                        selected: _type == type,
                        onTap: _isSubmitting ? null : () => _selectType(type),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: CoFitDimens.spacingLg),
              _FieldLabel(l10n.actionCardFormMotion),
              _MotionRow(
                type: _type,
                motionId: _motionId,
                label: _motionLabel,
                onTap: _isSubmitting ? null : _pickMotion,
              ),
              const SizedBox(height: CoFitDimens.spacingLg),
              _FieldLabel(l10n.actionCardFormDuration),
              Wrap(
                spacing: CoFitDimens.spacingSm,
                runSpacing: CoFitDimens.spacingSm,
                children: [
                  for (final preset in _durationPresets)
                    _SelectChip(
                      label: preset < Duration.secondsPerMinute
                          ? l10n.actionCardFormPresetSeconds(preset)
                          : l10n.actionCardFormPresetMinutes(
                              preset ~/ Duration.secondsPerMinute,
                            ),
                      selected: _presetDurationSec == preset,
                      onTap: _isSubmitting
                          ? null
                          : () => setState(() => _presetDurationSec = preset),
                    ),
                  _SelectChip(
                    label: l10n.actionCardFormDurationCustom,
                    selected: _isCustomDuration,
                    onTap: _isSubmitting
                        ? null
                        : () => setState(() => _presetDurationSec = null),
                  ),
                ],
              ),
              if (_isCustomDuration) ...[
                const SizedBox(height: CoFitDimens.spacingSm),
                TextField(
                  controller: _customDurationController,
                  enabled: !_isSubmitting,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.actionCardFormDurationCustomLabel,
                  ),
                ),
              ],
              const SizedBox(height: CoFitDimens.spacingLg),
              _FieldLabel(l10n.actionCardFormIntensity),
              Wrap(
                spacing: CoFitDimens.spacingSm,
                children: [
                  for (final stored in CardIntensity.all)
                    _SelectChip(
                      label: cardIntensityName(l10n, stored),
                      selected: _intensity == stored,
                      onTap: _isSubmitting
                          ? null
                          : () => setState(
                              () => _intensity = _intensity == stored
                                  ? null
                                  : stored,
                            ),
                    ),
                ],
              ),
              const SizedBox(height: CoFitDimens.spacingLg),
              _FieldLabel(l10n.actionCardFormAmounts),
              Wrap(
                spacing: CoFitDimens.spacingSm,
                runSpacing: CoFitDimens.spacingSm,
                children: [
                  for (final kind in CardAmountKind.all)
                    _SelectChip(
                      key: ValueKey('card_amount_${kind.key}'),
                      label: _amounts[kind.key] == null
                          ? cardAmountKindName(l10n, kind.key)
                          : l10n.actionCardFormAmountChipSelected(
                              cardAmountKindName(l10n, kind.key),
                              cardAmountText(l10n, _amounts[kind.key]!),
                            ),
                      selected: _amounts.containsKey(kind.key),
                      onTap: _isSubmitting ? null : () => _toggleAmount(kind),
                    ),
                ],
              ),
              const SizedBox(height: CoFitDimens.spacingXl),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: FilledButton(
                  onPressed: _canSubmit ? _submit : null,
                  style: FilledButton.styleFrom(
                    disabledBackgroundColor: colors.primaryMain.withValues(
                      alpha: CoFitOpacities.disabledFill,
                    ),
                    disabledForegroundColor: colors.primaryOn.withValues(
                      alpha: CoFitOpacities.disabledOn,
                    ),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          width: CoFitDimens.spacingLg,
                          height: CoFitDimens.spacingLg,
                          child: CircularProgressIndicator(
                            strokeWidth: CoFitDimens.borderWidthFocus,
                            color: colors.primaryOn,
                          ),
                        )
                      : Text(
                          isEditing
                              ? l10n.actionCardFormSaveChanges
                              : l10n.actionCardCreate,
                        ),
                ),
              ),
              if (_saveFailed) ...[
                const SizedBox(height: CoFitDimens.spacingMd),
                Text(
                  l10n.actionCardFormSaveFailed,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.statusDanger),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 「动作」行:左侧 loop 预览小人,中间动作名,右侧箭头;点按打开选择器。
class _MotionRow extends StatelessWidget {
  const _MotionRow({
    required this.type,
    required this.motionId,
    required this.label,
    this.onTap,
  });

  final ActionType type;
  final String? motionId;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: CoFitDimens.sizeMinTapTarget,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: CoFitDimens.spacingMd,
          vertical: CoFitDimens.spacingSm,
        ),
        decoration: BoxDecoration(
          color: colors.bgDeep,
          borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
          border: Border.all(
            color: colors.borderStrong,
            width: CoFitDimens.borderWidthHairline,
          ),
        ),
        child: Row(
          children: [
            MotionPreviewFigure(
              type: type,
              motionId: motionId,
              figureHeight: CoFitDimens.sizeFigureFriend,
            ),
            const SizedBox(width: CoFitDimens.spacingMd),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
              ),
            ),
            Icon(Icons.chevron_right, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return Padding(
      padding: const EdgeInsets.only(bottom: CoFitDimens.spacingSm),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colors.textTertiary,
          fontWeight: CoFitFontWeights.label,
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type, required this.selected, this.onTap});

  final ActionType type;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final typeColor = type.mainOf(colors);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: CoFitDimens.spacingSm),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? type.subtleOf(colors) : colors.bgDeep,
          borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
          border: Border.all(
            color: selected ? typeColor : colors.borderStrong,
            width: selected
                ? CoFitDimens.borderWidthFocus
                : CoFitDimens.borderWidthHairline,
          ),
        ),
        child: Text(
          type.labelOf(context.l10n),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: selected ? typeColor : colors.textSecondary,
            fontWeight: selected
                ? CoFitFontWeights.heading
                : CoFitFontWeights.label,
          ),
        ),
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.selected,
    this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: CoFitDimens.spacingMd,
          vertical: CoFitDimens.spacingXs,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.primarySubtle : colors.bgDeep,
          borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
          border: Border.all(
            color: selected ? colors.borderFocus : colors.borderStrong,
            width: selected
                ? CoFitDimens.borderWidthFocus
                : CoFitDimens.borderWidthHairline,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: selected ? colors.primaryMain : colors.textSecondary,
            fontWeight: selected
                ? CoFitFontWeights.heading
                : CoFitFontWeights.label,
          ),
        ),
      ),
    );
  }
}
