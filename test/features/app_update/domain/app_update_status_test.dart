import 'package:cofit/features/app_update/domain/app_update_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AppUpdateStatus resolve(int? current, {String min = '', String rec = ''}) {
    return resolveAppUpdateStatus(
      currentBuild: current,
      minSupportedBuild: min,
      recommendedBuild: rec,
    );
  }

  group('resolveAppUpdateStatus', () {
    test('没有任何版本线 → 不限制', () {
      expect(resolve(10), AppUpdateStatus.upToDate);
    });

    test('低于最低支持版本 → 必须更新', () {
      expect(resolve(10, min: '12'), AppUpdateStatus.required);
    });

    test('等于最低支持版本 → 不限制', () {
      expect(resolve(12, min: '12'), AppUpdateStatus.upToDate);
    });

    test('不低于最低、低于建议 → 建议更新', () {
      expect(resolve(12, min: '12', rec: '13'), AppUpdateStatus.recommended);
      expect(resolve(10, rec: '11'), AppUpdateStatus.recommended);
    });

    test('同时低于两条线 → 只算必须更新', () {
      expect(resolve(10, min: '12', rec: '14'), AppUpdateStatus.required);
    });

    test('不低于建议版本 → 不限制', () {
      expect(resolve(14, min: '12', rec: '14'), AppUpdateStatus.upToDate);
    });

    test('按数字比较,不按字符串:9 低于 10', () {
      expect(resolve(9, min: '10'), AppUpdateStatus.required);
      expect(resolve(10, min: '9'), AppUpdateStatus.upToDate);
    });

    test('版本线乱填 / 非正数 → 当作没有这条线', () {
      expect(resolve(10, min: 'abc'), AppUpdateStatus.upToDate);
      expect(resolve(10, min: '1.0.2'), AppUpdateStatus.upToDate);
      expect(resolve(10, min: '0'), AppUpdateStatus.upToDate);
      expect(resolve(10, min: '-5'), AppUpdateStatus.upToDate);
      expect(resolve(10, rec: 'later'), AppUpdateStatus.upToDate);
    });

    test('前后空白不影响', () {
      expect(resolve(10, min: ' 12 '), AppUpdateStatus.required);
    });

    test('读不到本机版本号 → 不限制(宁可放过,不能误挡)', () {
      expect(resolve(null, min: '999', rec: '999'), AppUpdateStatus.upToDate);
    });
  });

  group('shouldPromptRecommendedUpdate', () {
    test('从没提示过 → 提示', () {
      expect(
        shouldPromptRecommendedUpdate(
          recommendedBuild: 11,
          lastPromptedBuild: null,
        ),
        isTrue,
      );
    });

    test('同一个建议版本提示过 → 不再提示', () {
      expect(
        shouldPromptRecommendedUpdate(
          recommendedBuild: 11,
          lastPromptedBuild: 11,
        ),
        isFalse,
      );
    });

    test('建议版本调高 → 再提示一次', () {
      expect(
        shouldPromptRecommendedUpdate(
          recommendedBuild: 12,
          lastPromptedBuild: 11,
        ),
        isTrue,
      );
    });

    test('建议版本调低 → 不提示', () {
      expect(
        shouldPromptRecommendedUpdate(
          recommendedBuild: 11,
          lastPromptedBuild: 12,
        ),
        isFalse,
      );
    });
  });
}
