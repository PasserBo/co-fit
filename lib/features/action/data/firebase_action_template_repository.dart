import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entity/action_source.dart';
import '../domain/entity/action_template_card.dart';
import '../domain/entity/action_type.dart';
import '../domain/entity/card_scene_tag.dart';
import '../domain/official_card_name.dart';
import 'action_template_repository.dart';

class FirebaseActionTemplateRepository implements ActionTemplateRepository {
  /// [languageTag] 给出当前界面语言的语言键(`AppLocale.tag` 的四种之一),
  /// 每次读卡时取一次,官方卡的名字按它选。
  FirebaseActionTemplateRepository({
    required String Function() languageTag,
    FirebaseFirestore? firestore,
  }) : _languageTag = languageTag,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final String Function() _languageTag;
  final FirebaseFirestore _firestore;

  @override
  Future<List<ActionTemplateCard>> getTemplateCards() async {
    final snapshot = await _firestore.collection('card_templates').get();
    if (snapshot.docs.isEmpty) {
      throw StateError('No card templates configured');
    }

    final languageTag = _languageTag();
    return snapshot.docs
        .map(
          (doc) => cardFromData(doc.id, doc.data(), languageTag: languageTag),
        )
        .toList(growable: false);
  }

  /// 一份 `card_templates` 文档 → 卡。不碰 Firestore,测试直接喂 map。
  ///
  /// 卡名按 [languageTag] 从 `names` 里取,规则见 [pickOfficialCardName];
  /// `name`(简体中文)仍是必填:旧版 App 只认它,新版在 `names` 缺失时也靠它兜底。
  static ActionTemplateCard cardFromData(
    String id,
    Map<String, dynamic> data, {
    required String languageTag,
  }) {
    final defaultDurationSecValue = data['defaultDurationSec'];
    final rawType = _readRequiredString(data, 'type', id);

    return ActionTemplateCard(
      id: id,
      name: pickOfficialCardName(
        names: data['names'],
        languageTag: languageTag,
        legacyName: _readRequiredString(data, 'name', id),
      ),
      type: ActionType.fromRaw(rawType),
      rawType: rawType,
      source: ActionSource.fromRaw(data['source'] as String?),
      ablyActionId: _readRequiredString(data, 'ablyActionId', id),
      defaultDurationSec: _readRequiredInt(
        defaultDurationSecValue,
        fieldName: 'defaultDurationSec',
        templateId: id,
      ),
      intensityBaseline: _readMap(data['intensityBaseline']),
      motionId: _readOptionalString(data['motionId']),
      order: _readOptionalInt(data['order']) ?? 0,
      tags: CardSceneTag.listFrom(data['tags']),
    );
  }

  static String? _readOptionalString(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static int? _readOptionalInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return null;
  }

  static String _readRequiredString(
    Map<String, dynamic> data,
    String fieldName,
    String templateId,
  ) {
    final value = data[fieldName];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw StateError(
      'Card template $templateId has no valid field: $fieldName',
    );
  }

  static int _readRequiredInt(
    Object? value, {
    required String fieldName,
    required String templateId,
  }) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.toInt();
    }
    throw StateError(
      'Card template $templateId has no valid field: $fieldName',
    );
  }

  static Map<String, dynamic> _readMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return const <String, dynamic>{};
  }
}
