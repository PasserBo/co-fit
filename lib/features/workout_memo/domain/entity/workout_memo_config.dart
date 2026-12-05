import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_memo_config.freezed.dart';

/// 一个感受档位:保存的是 [key],[label] 与 [emoji] 只是展示。
/// [label] 是配置里写的文字(远程配置按语言给的,解析时已选好当前语言);
/// 内置的三档在界面上按语言取文案(`presentation/memo_feel_text.dart`),
/// 这里的中文只是它们的简体原文。
@freezed
abstract class MemoFeel with _$MemoFeel {
  const factory MemoFeel({
    required String key,
    required String label,
    @Default('') String emoji,
  }) = _MemoFeel;
}

/// 运动 memo 的内容配置(design.md §3)。可远程调整;读不到或无法识别的
/// 部分回退到 [defaults]。
@freezed
abstract class WorkoutMemoConfig with _$WorkoutMemoConfig {
  const WorkoutMemoConfig._();

  const factory WorkoutMemoConfig({
    @Default([
      MemoFeel(key: 'easy', label: '轻松', emoji: '😌'),
      MemoFeel(key: 'ok', label: '刚好', emoji: '🙂'),
      MemoFeel(key: 'hard', label: '吃力', emoji: '😮‍💨'),
    ])
    List<MemoFeel> feels,

    /// 完成后多久之内今日面板还问「刚才这张」。
    @Default(30) int promptWindowMinutes,

    /// 一句话的长度上限(服务端硬上限是 500)。
    @Default(100) int noteMaxLength,
  }) = _WorkoutMemoConfig;

  static const defaults = WorkoutMemoConfig();

  /// 服务端规则里的硬上限。
  static const maxNoteLength = 500;

  Duration get promptWindow => Duration(minutes: promptWindowMinutes);

  /// 空串、非法 JSON、不是对象 → 整份默认值;单个字段缺失或不合法 →
  /// 只有那个字段用默认值。永不抛出。
  ///
  /// 档位的 `label` 可以是一个字符串(所有语言都显示它),也可以是按语言键
  /// 给的对象(`{"en": "Easy", "ja": "らく", "zh-Hans": "轻松"}`):取 [languageTag]
  /// 那一种,没有就取英文,再没有取第一个。
  static WorkoutMemoConfig parse(
    String? raw, {
    String languageTag = 'zh-Hans',
  }) {
    if (raw == null || raw.trim().isEmpty) {
      return defaults;
    }
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return defaults;
    }
    if (decoded is! Map) {
      return defaults;
    }
    final rawFeels = decoded['feels'];
    return WorkoutMemoConfig(
      feels: rawFeels is List ? _feels(rawFeels, languageTag) : defaults.feels,
      promptWindowMinutes: _int(
        decoded['promptWindowMinutes'],
        0,
        24 * 60,
        defaults.promptWindowMinutes,
      ),
      noteMaxLength: _int(
        decoded['noteMaxLength'],
        1,
        maxNoteLength,
        defaults.noteMaxLength,
      ),
    );
  }

  /// 丢掉不合法的档位与重复的 key;写了空数组 = 不问感受。
  static List<MemoFeel> _feels(List<Object?> raw, String languageTag) {
    final seen = <String>{};
    return [
      for (final item in raw)
        if (item is Map)
          if (item['key'] case final String key when key.isNotEmpty)
            if (_label(item['label'], languageTag) case final String label)
              if (seen.add(key))
                MemoFeel(
                  key: key,
                  label: label,
                  emoji: item['emoji'] is String ? item['emoji'] as String : '',
                ),
    ];
  }

  /// 一个字符串,或按语言键给的对象;都不是或为空 → null(这一档丢掉)。
  static String? _label(Object? raw, String languageTag) {
    if (raw is String) {
      return raw.isEmpty ? null : raw;
    }
    if (raw is! Map) {
      return null;
    }
    String? pick(Object? value) =>
        value is String && value.isNotEmpty ? value : null;
    return pick(raw[languageTag]) ??
        pick(raw['en']) ??
        raw.values.map(pick).firstWhere((v) => v != null, orElse: () => null);
  }

  static int _int(Object? value, int min, int max, int fallback) =>
      value is int && value >= min && value <= max ? value : fallback;
}
