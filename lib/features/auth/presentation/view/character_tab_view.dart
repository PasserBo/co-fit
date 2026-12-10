import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../growth/presentation/view/character_page_view.dart';
import '../../usecase/sign_out_usecase.dart';
import 'my_page_view.dart';

/// 导航第三个位置(change add-character-page):平时是小人页,点右上角的齿轮
/// 换成设置(原来的「我的」页内容),再点关闭回到小人页。
///
/// 设置不是压栈的新页面,而是同一个位置里换内容:退出登录、删除账号时
/// 整个 App 会被换成登录页,压在上面的页面不会跟着消失。
class CharacterTabView extends StatefulWidget {
  const CharacterTabView({
    required this.user,
    required this.signOutUsecase,
    super.key,
  });

  final User user;
  final SignOutUsecase signOutUsecase;

  @override
  State<CharacterTabView> createState() => _CharacterTabViewState();
}

class _CharacterTabViewState extends State<CharacterTabView> {
  bool _settingsOpen = false;

  String _fallbackName(AppLocalizations l10n) {
    final email = widget.user.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return l10n.authAnonymousName;
  }

  @override
  Widget build(BuildContext context) {
    // 两边都留在树里:切回来时滚动位置与状态还在。
    return IndexedStack(
      index: _settingsOpen ? 1 : 0,
      children: [
        CharacterPageView(
          fallbackName: _fallbackName(context.l10n),
          onOpenSettings: () => setState(() => _settingsOpen = true),
        ),
        MyPageView(
          user: widget.user,
          signOutUsecase: widget.signOutUsecase,
          asSettings: true,
          onClose: () => setState(() => _settingsOpen = false),
        ),
      ],
    );
  }
}
