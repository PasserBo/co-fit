import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_error_text.dart';
import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/analytics/analytics_tracker.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/flags/feature_flags_provider.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/repository/auth_repository.dart';
import '../../provider/auth_usecase_providers.dart';
import '../widget/auth_provider_button.dart';
import '../widget/legal_consent_footer.dart';
import '../widget/login_brand_block.dart';

/// 登录页(#19a 定稿)。
/// 结构:品牌区 → Apple(HIG 黑白,最上)→ Google → 分隔
/// → 邮箱/密码折叠表单(登录/注册切换 + 忘记密码)。
class LoginPageView extends ConsumerStatefulWidget {
  const LoginPageView({super.key});

  @override
  ConsumerState<LoginPageView> createState() => _LoginPageViewState();
}

class _LoginPageViewState extends ConsumerState<LoginPageView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isEmailFormExpanded = false;
  bool _isRegisterMode = false;
  bool _isSubmittingEmail = false;
  bool _isSubmittingGoogle = false;
  bool _isSubmittingApple = false;
  String? _errorMessage;
  String? _infoMessage;

  /// 密码最短长度(Firebase 邮箱账号的下限)。
  static const _passwordMinLength = 6;

  bool get _isBusy =>
      _isSubmittingEmail || _isSubmittingGoogle || _isSubmittingApple;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// 统计「新账号建好」(`sign_up_completed`)。tracker 要在 await 之前取:
  /// 登录成功后 AuthGate 可能已经把本页换掉,之后不能再用 ref。
  static void _logSignUp(AnalyticsTracker analytics, String method) {
    unawaited(
      analytics.log(AnalyticsEvents.signUpCompleted, {
        AnalyticsEvents.pMethod: method,
      }),
    );
  }

  /// Apple / Google 登录:只有这次建了新账号才算注册,老账号登录不记。
  static void _logSignUpIfNewAccount(
    AnalyticsTracker analytics,
    UserCredential credential,
    String method,
  ) {
    if (credential.additionalUserInfo?.isNewUser ?? false) {
      _logSignUp(analytics, method);
    }
  }

  Future<void> _signInWithApple() async {
    final l10n = context.l10n;
    final analytics = ref.read(analyticsTrackerProvider);
    setState(() {
      _isSubmittingApple = true;
      _errorMessage = null;
      _infoMessage = null;
    });
    try {
      final credential = await ref
          .read(signInWithAppleUsecaseProvider)
          .execute();
      _logSignUpIfNewAccount(
        analytics,
        credential,
        AnalyticsEvents.methodApple,
      );
    } on AuthCancelledException {
      // 用户主动取消,静默返回。
    } on FirebaseAuthException catch (error) {
      _showError(
        authErrorText(l10n, error, fallback: l10n.authAppleSignInFailed),
      );
    } catch (_) {
      _showError(l10n.authAppleSignInFailed);
    } finally {
      if (mounted) {
        setState(() => _isSubmittingApple = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    final l10n = context.l10n;
    final analytics = ref.read(analyticsTrackerProvider);
    setState(() {
      _isSubmittingGoogle = true;
      _errorMessage = null;
      _infoMessage = null;
    });
    try {
      final credential = await ref
          .read(signInWithGoogleUsecaseProvider)
          .execute();
      _logSignUpIfNewAccount(
        analytics,
        credential,
        AnalyticsEvents.methodGoogle,
      );
    } on AuthCancelledException {
      // 用户主动取消,静默返回。
    } on FirebaseAuthException catch (error) {
      _showError(
        authErrorText(l10n, error, fallback: l10n.authGoogleSignInFailed),
      );
    } catch (_) {
      _showError(l10n.authGoogleSignInFailed);
    } finally {
      if (mounted) {
        setState(() => _isSubmittingGoogle = false);
      }
    }
  }

  Future<void> _submitEmailForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final l10n = context.l10n;
    final analytics = ref.read(analyticsTrackerProvider);
    setState(() {
      _isSubmittingEmail = true;
      _errorMessage = null;
      _infoMessage = null;
    });
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      if (_isRegisterMode) {
        await ref
            .read(registerUsecaseProvider)
            .execute(email: email, password: password);
        // 邮箱注册成功一定是新账号;邮箱登录不记。
        _logSignUp(analytics, AnalyticsEvents.methodEmail);
      } else {
        await ref
            .read(signInUsecaseProvider)
            .execute(email: email, password: password);
      }
    } on FirebaseAuthException catch (error) {
      _showError(
        authErrorText(
          l10n,
          error,
          fallback: l10n.authEmailAuthFailed,
          emailFlow: true,
        ),
      );
    } catch (_) {
      _showError(l10n.authUnknownError);
    } finally {
      if (mounted) {
        setState(() => _isSubmittingEmail = false);
      }
    }
  }

  Future<void> _sendPasswordReset() async {
    final l10n = context.l10n;
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError(l10n.authResetNeedsEmail);
      return;
    }
    setState(() {
      _errorMessage = null;
      _infoMessage = null;
    });
    try {
      await ref.read(sendPasswordResetUsecaseProvider).execute(email: email);
      if (!mounted) {
        return;
      }
      setState(() {
        _infoMessage = l10n.authResetEmailSent(email);
      });
    } on FirebaseAuthException catch (error) {
      _showError(
        authErrorText(
          l10n,
          error,
          fallback: l10n.authResetEmailFailed,
          emailFlow: true,
        ),
      );
    } catch (_) {
      _showError(l10n.authResetEmailFailed);
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    setState(() => _errorMessage = message);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.bgApp,
      // 顶部 lime 径向环境光(#19a)
      // 点输入框以外的地方收起键盘(iOS 的数字 / 邮箱键盘没有收起键)。
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.6),
              radius: 1,
              colors: [
                colors.primaryMain.withValues(alpha: CoFitOpacities.faint),
                Colors.transparent,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(CoFitDimens.spacing2xl),
                child: ConstrainedBox(
                  // 大屏(iPad/横屏)下表单不无限拉宽,取 iPhone 视口级宽度。
                  constraints: const BoxConstraints(
                    maxWidth: CoFitDimens.sizeAuthFormMaxWidth,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 品牌区(#19a):bob 小人 + 两侧斜插卡牌
                      const Center(child: LoginBrandBlock()),
                      const SizedBox(height: CoFitDimens.spacingSm),
                      Text(
                        'CoFit',
                        textAlign: TextAlign.center,
                        style: textTheme.displaySmall?.copyWith(
                          color: colors.primaryMain,
                          fontWeight: CoFitFontWeights.heading,
                        ),
                      ),
                      const SizedBox(height: CoFitDimens.spacingXs),
                      Text(
                        l10n.authTagline,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: CoFitDimens.spacing3xl),
                      // Apple 登录(#19a:HIG 黑白款,置于最上方)
                      AuthProviderButton(
                        apple: true,
                        icon: Icon(
                          Icons.apple_rounded,
                          color: colors.primaryOn,
                          size: CoFitDimens.sizeBannerIcon,
                        ),
                        label: l10n.authSignInWithApple,
                        isLoading: _isSubmittingApple,
                        onPressed: _isBusy ? null : _signInWithApple,
                      ),
                      // Google 登录由 Remote Config `auth_google_enabled` 控制,默认关
                      if (ref
                          .watch(featureFlagsValueProvider)
                          .authGoogleEnabled) ...[
                        const SizedBox(height: CoFitDimens.spacingSm),
                        AuthProviderButton(
                          icon: Icon(
                            Icons.g_mobiledata_rounded,
                            color: colors.textPrimary,
                            size: CoFitDimens.sizeBannerIcon,
                          ),
                          label: l10n.authSignInWithGoogle,
                          isLoading: _isSubmittingGoogle,
                          onPressed: _isBusy ? null : _signInWithGoogle,
                        ),
                      ],
                      const SizedBox(height: CoFitDimens.spacingXl),
                      Row(
                        children: [
                          Expanded(child: Divider(color: colors.borderStrong)),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: CoFitDimens.spacingMd,
                            ),
                            child: Text(
                              l10n.authOrDivider,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.textTertiary,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: colors.borderStrong)),
                        ],
                      ),
                      const SizedBox(height: CoFitDimens.spacingXl),
                      if (!_isEmailFormExpanded)
                        SizedBox(
                          height: CoFitDimens.sizeMinTapTarget,
                          child: TextButton(
                            onPressed: _isBusy
                                ? null
                                : () => setState(
                                    () => _isEmailFormExpanded = true,
                                  ),
                            child: Text(
                              l10n.authUseEmail,
                              style: TextStyle(color: colors.textSecondary),
                            ),
                          ),
                        )
                      else
                        _buildEmailForm(colors),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: CoFitDimens.spacingMd),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.statusDanger),
                        ),
                      ],
                      if (_infoMessage != null) ...[
                        const SizedBox(height: CoFitDimens.spacingMd),
                        Text(
                          _infoMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.statusInfo),
                        ),
                      ],
                      const SizedBox(height: CoFitDimens.spacingXl),
                      const LegalConsentFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailForm(CoFitColors colors) {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _emailController,
            enabled: !_isBusy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.authEmailLabel),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) {
                return l10n.authEmailRequired;
              }
              if (!text.contains('@')) {
                return l10n.authEmailInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: CoFitDimens.spacingMd),
          TextFormField(
            controller: _passwordController,
            enabled: !_isBusy,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (!_isBusy) {
                _submitEmailForm();
              }
            },
            decoration: InputDecoration(labelText: l10n.authPasswordLabel),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) {
                return l10n.authPasswordRequired;
              }
              if (text.length < _passwordMinLength) {
                return l10n.authPasswordTooShort(_passwordMinLength);
              }
              return null;
            },
          ),
          const SizedBox(height: CoFitDimens.spacingLg),
          SizedBox(
            height: CoFitDimens.sizeMinTapTarget,
            child: FilledButton(
              onPressed: _isBusy ? null : _submitEmailForm,
              child: _isSubmittingEmail
                  ? SizedBox(
                      width: CoFitDimens.spacingLg,
                      height: CoFitDimens.spacingLg,
                      child: CircularProgressIndicator(
                        strokeWidth: CoFitDimens.borderWidthFocus,
                        color: colors.primaryOn,
                      ),
                    )
                  : Text(_isRegisterMode ? l10n.authRegister : l10n.authSignIn),
            ),
          ),
          // 一行放得下就左右分开;放不下(日文、小屏、大字号)就上下排、居中。
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            overflowAlignment: OverflowBarAlignment.center,
            children: [
              TextButton(
                onPressed: _isBusy
                    ? null
                    : () {
                        setState(() {
                          _isRegisterMode = !_isRegisterMode;
                          _errorMessage = null;
                          _infoMessage = null;
                        });
                      },
                child: Text(
                  _isRegisterMode
                      ? l10n.authSwitchToSignIn
                      : l10n.authSwitchToRegister,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.textSecondary),
                ),
              ),
              if (!_isRegisterMode)
                TextButton(
                  onPressed: _isBusy ? null : _sendPasswordReset,
                  child: Text(
                    l10n.authForgotPassword,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.textTertiary),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
