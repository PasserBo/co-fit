import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 一条文案里用到的占位符名字。认得 ICU 的复数 / 选择写法:
/// `{count, plural, =1{1 card} other{{count} cards}}` → {count}(分支里的文字不算)。
Set<String> placeholders(String message) {
  final names = <String>{};
  var i = 0;

  void parseMessage() {
    while (i < message.length) {
      final c = message[i];
      if (c == '}') {
        return;
      }
      if (c != '{') {
        i++;
        continue;
      }
      i++;
      final start = i;
      while (i < message.length && message[i] != ',' && message[i] != '}') {
        i++;
      }
      names.add(message.substring(start, i).trim());
      if (i >= message.length) {
        return;
      }
      if (message[i] == '}') {
        i++;
        continue;
      }
      // `{name, plural|select, 分支…}`:跳过类型,再逐个分支解析。
      i++;
      while (i < message.length && message[i] != ',' && message[i] != '}') {
        i++;
      }
      if (i < message.length && message[i] == ',') {
        i++;
      }
      while (i < message.length) {
        while (i < message.length && message[i] != '{' && message[i] != '}') {
          i++;
        }
        if (i >= message.length) {
          return;
        }
        if (message[i] == '}') {
          i++;
          break;
        }
        i++;
        parseMessage();
        if (i < message.length && message[i] == '}') {
          i++;
        }
      }
    }
  }

  parseMessage();
  return names;
}

/// 文案表的把关:每种语言的键、占位符都和模板(英文)一致,英文里不混入中日文。
/// 新加文案漏了某种语言时,这里会失败并指出是哪个键。
void main() {
  placeholderParserTests();

  const dir = 'lib/l10n';
  const template = 'app_en.arb';
  const others = ['app_ja.arb', 'app_zh.arb', 'app_zh_Hant.arb'];

  Map<String, dynamic> read(String name) =>
      jsonDecode(File('$dir/$name').readAsStringSync()) as Map<String, dynamic>;

  Set<String> messageKeys(Map<String, dynamic> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  final en = read(template);
  final enKeys = messageKeys(en);

  test('文案表文件齐全,没有多余的语言', () {
    final files = Directory(dir)
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.endsWith('.arb'))
        .toSet();
    expect(files, {template, ...others});
  });

  test('英文每个键都有说明(给翻译的人看)', () {
    for (final key in enKeys) {
      final meta = en['@$key'];
      expect(
        meta is Map && (meta['description'] as String?)?.isNotEmpty == true,
        isTrue,
        reason: '$template: "$key" 缺少 @$key.description',
      );
    }
  });

  test('英文里没有中日文字符', () {
    final cjk = RegExp(r'[぀-ヿ一-鿿]');
    for (final key in enKeys) {
      expect(
        cjk.hasMatch(en[key] as String),
        isFalse,
        reason: '$template: "$key" 含中日文字符',
      );
    }
  });

  for (final name in others) {
    test('$name 的键与占位符和英文一致', () {
      final arb = read(name);
      final keys = messageKeys(arb);
      expect(enKeys.difference(keys), isEmpty, reason: '$name 缺少这些键');
      expect(keys.difference(enKeys), isEmpty, reason: '$name 多出这些键(英文模板里没有)');
      for (final key in enKeys.intersection(keys)) {
        final value = arb[key] as String;
        expect(value.trim(), isNotEmpty, reason: '$name: "$key" 是空的');
        expect(
          placeholders(value),
          placeholders(en[key] as String),
          reason: '$name: "$key" 的占位符与英文不一致',
        );
      }
    });
  }
}

// 占位符解析自身的检查(上面的把关依赖它)。
void placeholderParserTests() {
  test('占位符解析:普通、复数、嵌套', () {
    expect(placeholders('Hello'), isEmpty);
    expect(placeholders('{a} and {b}'), {'a', 'b'});
    expect(placeholders('{count, plural, =1{1 card} other{{count} cards}}'), {
      'count',
    });
    expect(
      placeholders('{n, plural, =1{{name} has one} other{{name} has {n}}}!'),
      {'n', 'name'},
    );
    expect(placeholders('还差 {count} 张'), {'count'});
  });
}
