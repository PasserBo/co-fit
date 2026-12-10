import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_avatar_colors.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/floating_dock.dart';
import '../../../action/presentation/action_template_usecase_provider.dart';
import '../../../action/presentation/view/workout_history_page_view.dart';
import '../../../avatar/presentation/idle_avatar_figure.dart';
import '../../../avatar/presentation/motion_names.dart';
import '../../../daily_goal/presentation/view/daily_progress_history_header_view.dart';
import '../../../home_sheet/presentation/widget/home_sheet_panel.dart';
import '../../../profile/provider/user_profile_provider.dart';
import '../../../profile/provider/user_profile_repository_provider.dart';
import '../../../streak/presentation/widget/streak_summary.dart';
import '../../../streak/provider/streak_providers.dart';
import '../../../sweat/presentation/widget/sweat_sheet.dart';
import '../../../sweat/provider/sweat_providers.dart';
import '../../../workout_stats/provider/workout_stats_providers.dart';
import '../../provider/growth_providers.dart';
import '../growth_texts.dart';
import '../widget/body_color_sheet.dart';
import '../widget/character_hero.dart';

/// 小人页(change add-character-page,种子版本):以小人为主角——现在的样子、
/// 长到了哪里、最近的运动;外观在这里改;右上角进设置(账号、房间、通知等)。
class CharacterPageView extends ConsumerWidget {
  const CharacterPageView({
    required this.fallbackName,
    required this.onOpenSettings,
    super.key,
  });

  /// 资料还没读到时显示的名字。
  final String fallbackName;
  final VoidCallback onOpenSettings;

  Future<void> _pickBodyColor(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final current = ref.read(ownBodyColorProvider);
    // 还没选过时,选了现在这个颜色(白)也要保存:表示「就要白色」。
    final chosenBefore = ref.read(hasChosenBodyColorProvider);
    final picked = await BodyColorSheet.show(context, current: current);
    final profile = ref.read(userProfileProvider).value;
    if (picked == null ||
        profile == null ||
        (picked == current && chosenBefore)) {
      return;
    }
    try {
      await ref
          .read(updateProfileUsecaseProvider)
          .execute(
            profile.copyWith(
              avatarConfig: {...profile.avatarConfig, 'bodyColor': picked},
            ),
          );
    } catch (error) {
      debugPrint('save body color failed: $error');
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.bodyColorSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    final nickname = ref.watch(userProfileProvider).value?.nickname.trim();
    final look = ref.watch(ownAvatarLookProvider);
    final bodyColor = ref.watch(ownBodyColorProvider);
    final colorChosen = ref.watch(hasChosenBodyColorProvider);
    final habitName = motionDisplayName(l10n, look.habit);
    final streak = ref.watch(streakStatusProvider);

    // 图鉴:做过的、而且现在认识的卡 / 现在可用的卡。
    final cards = ref.watch(templateCardsProvider).value;
    final sweat = ref.watch(sweatBalanceProvider);
    final stats = ref.watch(cardStatsStreamProvider).value ?? const {};
    final done = cards == null
        ? 0
        : cards.where((card) => (stats[card.id]?.total ?? 0) > 0).length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            CoFitDimens.spacingLg,
            CoFitDimens.spacingSm,
            CoFitDimens.spacingLg,
            CoFitDimens.spacingLg,
          ),
          children: [
            Padding(
              // 标题行给悬浮 dock 让位(同牌库页)
              padding: const EdgeInsets.only(
                left: FloatingDock.collapsedWidth + CoFitDimens.spacingSm,
                bottom: CoFitDimens.spacingSm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      nickname == null || nickname.isEmpty
                          ? fallbackName
                          : nickname,
                      key: const ValueKey('character_name'),
                      style: textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('character_open_settings'),
                    tooltip: l10n.characterSettings,
                    onPressed: onOpenSettings,
                    icon: const Icon(Icons.settings_outlined),
                    color: colors.textSecondary,
                    constraints: const BoxConstraints(
                      minWidth: CoFitDimens.sizeMinTapTarget,
                      minHeight: CoFitDimens.sizeMinTapTarget,
                    ),
                  ),
                ],
              ),
            ),
            CharacterHero(
              figure: IdleAvatarFigure(
                figureHeight: CoFitDimens.sizeFigureCharacter,
                look: look,
              ),
              progress: ref.watch(growthProgressProvider),
              faction: ref.watch(factionProvider),
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            const DailyProgressHistoryHeaderView(),
            if (streak != null) ...[
              const SizedBox(height: CoFitDimens.spacingSm),
              HomeSheetModuleFrame(
                key: const ValueKey('character_streak'),
                child: StreakSummary(status: streak, longestAsTrailing: true),
              ),
            ],
            const SizedBox(height: CoFitDimens.spacingSm),
            Container(
              decoration: BoxDecoration(
                color: colors.bgSurface,
                borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
                border: Border.all(
                  color: colors.borderSubtle,
                  width: CoFitDimens.borderWidthHairline,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CharacterEntryRow(
                    key: const ValueKey('character_appearance'),
                    icon: Icons.palette_outlined,
                    label: l10n.characterAppearance,
                    // 还没选过:这一行自己提醒(不另外弹东西)。
                    value: colorChosen
                        ? bodyColorName(l10n, bodyColor)
                        : l10n.characterAppearanceUnset,
                    valueEmphasized: !colorChosen,
                    valueLeading: Container(
                      width: CoFitDimens.sizeStreakDot,
                      height: CoFitDimens.sizeStreakDot,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: CoFitAvatarColors.of(bodyColor),
                      ),
                    ),
                    onTap: () => _pickBodyColor(context, ref),
                  ),
                  if (habitName != null)
                    CharacterEntryRow(
                      key: const ValueKey('character_habit'),
                      icon: Icons.self_improvement_rounded,
                      label: l10n.characterHabit,
                      value: habitName,
                    ),
                  if (sweat != null)
                    CharacterEntryRow(
                      key: const ValueKey('character_sweat'),
                      icon: Icons.water_drop_outlined,
                      label: l10n.sweatName,
                      value: '$sweat',
                      onTap: () => SweatSheet.show(context, balance: sweat),
                    ),
                  if (cards != null)
                    CharacterEntryRow(
                      key: const ValueKey('character_collection'),
                      icon: Icons.collections_bookmark_outlined,
                      label: l10n.characterCollection,
                      value: l10n.characterCollectionValue(done, cards.length),
                    ),
                  CharacterEntryRow(
                    key: const ValueKey('character_history'),
                    icon: Icons.history_rounded,
                    label: l10n.characterHistory,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const WorkoutHistoryPageView(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
