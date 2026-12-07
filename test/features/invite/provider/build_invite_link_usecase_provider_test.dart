import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_provider.dart';
import 'package:cofit/features/invite/provider/invite_usecase_providers.dart';
import 'package:cofit/features/room/domain/entity/room_info_entity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<Uri> linkWith(String remoteHost) async {
    final container = ProviderContainer(
      overrides: [
        featureFlagsProvider.overrideWith(
          (ref) async => FeatureFlags(inviteLinkHost: remoteHost),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(featureFlagsProvider.future);
    return container
        .read(buildInviteLinkUsecaseProvider)
        .link(roomId: 'room-1', hash: 'h1');
  }

  test('远程参数为空:分享默认域名下的网页链接', () async {
    expect(
      '${await linkWith('')}',
      'https://cofit-lmdyd.web.app/r/room-1?h=h1',
    );
  });

  test('远程参数是本版本不认识的域名:忽略,退回默认域名', () async {
    expect((await linkWith('cofit.example')).host, 'cofit-lmdyd.web.app');
  });

  test('按房间生成与按 id 生成一致', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final usecase = container.read(buildInviteLinkUsecaseProvider);
    const room = RoomInfoEntity(
      roomId: 'room-1',
      name: '早起组',
      description: '',
      visibility: 'unlisted',
      ownerId: 'owner',
      shareLinkHash: 'h1',
      shareSalt: 'salt',
    );
    expect(
      usecase.execute(room: room),
      usecase.link(roomId: 'room-1', hash: 'h1'),
    );
  });
}
