import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/invite_link_entity.dart';
import '../../domain/invite_link_format.dart';

/// 「有邀请链接吗?」(spec「起名后可以粘贴邀请」,change add-invite-landing design.md §6)。
///
/// 关闭时返回认出的邀请;点「跳过」或下滑关掉返回 null。
/// 剪贴板只在点「粘贴」时读(spec「不主动读取剪贴板」);长按文本框用系统的粘贴也行。
/// 点「粘贴」后认出邀请就直接关闭,认不出就把内容留在框里并提示。
class InvitePasteSheet extends StatefulWidget {
  const InvitePasteSheet({super.key});

  @override
  State<InvitePasteSheet> createState() => _InvitePasteSheetState();
}

class _InvitePasteSheetState extends State<InvitePasteSheet> {
  final _controller = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final l10n = context.l10n;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) {
      return;
    }
    final text = data?.text ?? '';
    if (text.trim().isEmpty) {
      setState(() => _errorMessage = l10n.invitePasteClipboardEmpty);
      return;
    }
    _controller.text = text;
    _submit();
  }

  void _submit() {
    final invite = InviteLinkFormat.findInText(_controller.text);
    if (invite == null) {
      setState(() => _errorMessage = context.l10n.invitePasteNotFound);
      return;
    }
    Navigator.of(context).pop<InviteLinkEntity>(invite);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: CoFitDimens.spacingXl,
          right: CoFitDimens.spacingXl,
          top: CoFitDimens.spacingXl,
          bottom:
              CoFitDimens.spacingXl + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.invitePasteTitle,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: CoFitFontWeights.heading,
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingSm),
              Text(
                l10n.invitePasteBody,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingLg),
              // 多行:单行框会把粘贴进来的换行删掉,链接和下一行的字会粘在一起。
              TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() => _errorMessage = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.invitePasteFieldLabel,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: _pasteFromClipboard,
                  style: TextButton.styleFrom(
                    minimumSize: const Size.square(
                      CoFitDimens.sizeMinTapTarget,
                    ),
                  ),
                  icon: const Icon(Icons.content_paste_rounded),
                  label: Text(l10n.invitePasteFromClipboard),
                ),
              ),
              if (_errorMessage != null) ...[
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.statusDanger),
                ),
                const SizedBox(height: CoFitDimens.spacingSm),
              ],
              const SizedBox(height: CoFitDimens.spacingSm),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => FilledButton(
                    onPressed: _controller.text.trim().isEmpty ? null : _submit,
                    child: Text(l10n.invitePasteOpen),
                  ),
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingSm),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    l10n.invitePasteSkip,
                    style: TextStyle(color: colors.textTertiary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
