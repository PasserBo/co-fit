import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/flags/feature_flags_provider.dart';
import '../../room/data/room_repository_provider.dart';
import '../data/share_plus_invite_sharer.dart';
import '../domain/invite_link_hosts.dart';
import '../domain/invite_sharer.dart';
import '../usecase/build_invite_link_usecase.dart';
import '../usecase/resolve_invite_usecase.dart';

final resolveInviteUsecaseProvider = Provider<ResolveInviteUsecase>((ref) {
  return ResolveInviteUsecase(ref.watch(firebaseRoomRepositoryProvider));
});

/// 生成用的域名跟随远程参数 `invite_link_host`(防呆见 `InviteLinkHosts.shareHost`)。
final buildInviteLinkUsecaseProvider = Provider<BuildInviteLinkUsecase>((ref) {
  final remote = ref.watch(
    featureFlagsValueProvider.select((flags) => flags.inviteLinkHost),
  );
  return BuildInviteLinkUsecase(host: InviteLinkHosts.shareHost(remote));
});

/// 系统分享面板(测试里换成假的)。
final inviteSharerProvider = Provider<InviteSharer>(
  (ref) => const SharePlusInviteSharer(),
);
