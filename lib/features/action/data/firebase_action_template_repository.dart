import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entity/action_source.dart';
import '../domain/entity/action_template_card.dart';
import '../domain/entity/action_type.dart';
import 'action_template_repository.dart';

class FirebaseActionTemplateRepository implements ActionTemplateRepository {
  FirebaseActionTemplateRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<ActionTemplateCard>> getTemplateCards() async {
    final snapshot = await _firestore.collection('card_templates').get();
    if (snapshot.docs.isEmpty) {
      throw StateError('No card templates configured');
    }

    return snapshot.docs.map(_toTemplateCard).toList(growable: false);
  }

  ActionTemplateCard _toTemplateCard(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final defaultDurationSecValue = data['defaultDurationSec'];
    final rawType = _readRequiredString(data, 'type', doc.id);

    return ActionTemplateCard(
      id: doc.id,
      name: _readRequiredString(data, 'name', doc.id),
      type: ActionType.fromRaw(rawType),
      rawType: rawType,
      source: ActionSource.fromRaw(data['source'] as String?),
      ablyActionId: _readRequiredString(data, 'ablyActionId', doc.id),
      defaultDurationSec: _readRequiredInt(
        defaultDurationSecValue,
        fieldName: 'defaultDurationSec',
        templateId: doc.id,
      ),
      intensityBaseline: _readMap(data['intensityBaseline']),
      motionId: _readOptionalString(data['motionId']),
      order: _readOptionalInt(data['order']) ?? 0,
    );
  }

  String? _readOptionalString(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  int? _readOptionalInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return null;
  }

  String _readRequiredString(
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

  int _readRequiredInt(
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

  Map<String, dynamic> _readMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return const <String, dynamic>{};
  }
}
