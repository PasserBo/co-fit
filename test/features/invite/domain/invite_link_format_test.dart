import 'package:cofit/features/invite/domain/entity/invite_link_entity.dart';
import 'package:cofit/features/invite/domain/invite_link_format.dart';
import 'package:cofit/features/invite/domain/invite_link_hosts.dart';
import 'package:flutter_test/flutter_test.dart';

const _invite = InviteLinkEntity(roomId: 'room-123', hash: 'abc123def456');

InviteLinkEntity? _parse(String link) =>
    InviteLinkFormat.tryParse(Uri.parse(link));

void main() {
  group('生成网页链接', () {
    test('默认域名:https://cofit-lmdyd.web.app/r/<id>?h=<hash>,能解析回来', () {
      final uri = InviteLinkFormat.build(
        roomId: 'room-123',
        hash: 'abc123def456',
      );
      expect('$uri', 'https://cofit-lmdyd.web.app/r/room-123?h=abc123def456');
      expect(InviteLinkFormat.tryParse(uri), _invite);
    });

    test('调用方传入的域名', () {
      final uri = InviteLinkFormat.build(
        roomId: 'room-123',
        hash: 'abc123def456',
        host: InviteLinkHosts.defaultShareHost,
      );
      expect(uri.host, 'cofit-lmdyd.web.app');
    });
  });

  group('解析网页链接', () {
    test('末尾多一个 / 、http、大写域名、多余的查询参数都认', () {
      expect(
        _parse('https://cofit-lmdyd.web.app/r/room-123/?h=abc123def456'),
        _invite,
      );
      expect(
        _parse('http://cofit-lmdyd.web.app/r/room-123?h=abc123def456'),
        _invite,
      );
      expect(
        _parse('https://COFIT-LMDYD.web.app/r/room-123?h=abc123def456'),
        _invite,
      );
      expect(
        _parse(
          'https://cofit-lmdyd.web.app/r/room-123?ct=promo&h=abc123def456',
        ),
        _invite,
      );
    });

    test('清单外的域名不认(包括同项目的 firebaseapp.com)', () {
      expect(_parse('https://evil.example.com/r/room-123?h=x'), isNull);
      expect(
        _parse('https://cofit-lmdyd.firebaseapp.com/r/room-123?h=x'),
        isNull,
      );
    });

    test('路径不对不认', () {
      expect(_parse('https://cofit-lmdyd.web.app/room-123?h=x'), isNull);
      expect(_parse('https://cofit-lmdyd.web.app/x/room-123?h=x'), isNull);
      expect(_parse('https://cofit-lmdyd.web.app/r/room-123/more?h=x'), isNull);
      expect(_parse('https://cofit-lmdyd.web.app/r/?h=x'), isNull);
      expect(_parse('ftp://cofit-lmdyd.web.app/r/room-123?h=x'), isNull);
    });

    test('缺 h 或 h 为空返回 null', () {
      expect(_parse('https://cofit-lmdyd.web.app/r/room-123'), isNull);
      expect(_parse('https://cofit-lmdyd.web.app/r/room-123?h=%20'), isNull);
    });
  });

  group('旧的 App 专用链接永远可解析', () {
    test('cofit://room/<id>?h=<hash>', () {
      expect(_parse('cofit://room/room-123?h=abc123def456'), _invite);
    });

    test('scheme / host 不对不认', () {
      expect(_parse('https://room/abc?h=x'), isNull);
      expect(_parse('cofit://card/abc?h=x'), isNull);
    });

    test('缺 roomId 或 hash', () {
      expect(_parse('cofit://room?h=x'), isNull);
      expect(_parse('cofit://room/abc'), isNull);
      expect(_parse('cofit://room/abc?h='), isNull);
    });

    test('多余的路径段', () {
      expect(_parse('cofit://room/abc/def?h=x'), isNull);
    });
  });

  group('从一段文字里找邀请', () {
    const web = 'https://cofit-lmdyd.web.app/r/room-123?h=abc123def456';

    test('中文分享文案:链接紧挨着冒号', () {
      expect(
        InviteLinkFormat.findInText('来 CoFit 一起运动!加入我的房间「早起组」:$web'),
        _invite,
      );
    });

    test('日文 / 英文分享文案', () {
      expect(
        InviteLinkFormat.findInText('CoFitで一緒に運動しよう！ルーム「朝活」に参加してね：$web'),
        _invite,
      );
      expect(
        InviteLinkFormat.findInText(
          'Work out with me on CoFit! Join my room “Morning”: $web',
        ),
        _invite,
      );
    });

    test('链接后面紧跟着中文或句末标点', () {
      expect(InviteLinkFormat.findInText('$web加入吧'), _invite);
      expect(InviteLinkFormat.findInText('$web。'), _invite);
      expect(InviteLinkFormat.findInText('($web).'), _invite);
    });

    test('没写 https:// 的网页链接', () {
      expect(
        InviteLinkFormat.findInText(
          '点这里 cofit-lmdyd.web.app/r/room-123?h=abc123def456',
        ),
        _invite,
      );
    });

    test('旧格式也找得到', () {
      expect(
        InviteLinkFormat.findInText('加入:cofit://room/room-123?h=abc123def456'),
        _invite,
      );
    });

    test('第一个候选无效时继续找下一个', () {
      expect(
        InviteLinkFormat.findInText('cofit-lmdyd.web.app/r/room-x 和 $web'),
        _invite,
      );
    });

    test('没有邀请:清单外的域名、普通文字、空串', () {
      expect(
        InviteLinkFormat.findInText('https://evil.example.com/r/room-123?h=x'),
        isNull,
      );
      expect(InviteLinkFormat.findInText('room-123'), isNull);
      expect(InviteLinkFormat.findInText(''), isNull);
    });
  });

  group('生成用的域名(远程参数 invite_link_host)', () {
    test('空串 / 乱填 / 本版本不认识的域名:退回默认', () {
      expect(InviteLinkHosts.shareHost(''), 'cofit-lmdyd.web.app');
      expect(InviteLinkHosts.shareHost('  '), 'cofit-lmdyd.web.app');
      expect(InviteLinkHosts.shareHost('not a host'), 'cofit-lmdyd.web.app');
      expect(InviteLinkHosts.shareHost('cofit.app'), 'cofit-lmdyd.web.app');
    });

    test('清单里的域名:去掉空白、转小写后使用', () {
      expect(
        InviteLinkHosts.shareHost(' COFIT-LMDYD.web.app '),
        'cofit-lmdyd.web.app',
      );
    });
  });
}
