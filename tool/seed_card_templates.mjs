#!/usr/bin/env node
// 把 firestore/card_templates.json(SSOT)写入 Firestore `card_templates`。
//
// 用法(CI 或本地,需 GOOGLE_APPLICATION_CREDENTIALS 指向 service account):
//   node tool/seed_card_templates.mjs --project cofit-lmdyd [--dry-run] [--prune]
//
// - 默认只 upsert(set 覆盖同 id 文档),不删除线上多出来的文档;
// - --prune 才删除不在 JSON 里的文档(破坏性,workflow_dispatch 手动开启);
// - --dry-run 只打印将要发生的变更(仍要连线上读现有文档)。
//
// 只检查 JSON、不连线上(不需要凭证,也不需要装依赖):
//   node tool/seed_card_templates.mjs --validate-only
// (--validate-only 同时检查 firestore/card_template_drafts.json 里的草稿;部署时只读正式卡。
//  firestore/deck_templates.json 的官方牌组每次都检查,但不写进线上。)
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const args = process.argv.slice(2);
const flag = (name) => args.includes(name);
const option = (name) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
};

const validateOnly = flag('--validate-only');
const projectId = option('--project');
if (!projectId && !validateOnly) {
  console.error('缺少 --project <firebaseProjectId>');
  process.exit(2);
}
const dryRun = flag('--dry-run');
const prune = flag('--prune');

const here = path.dirname(fileURLToPath(import.meta.url));
const jsonPath = path.resolve(here, '..', 'firestore', 'card_templates.json');
const { templates, tagVocabulary } = JSON.parse(await readFile(jsonPath, 'utf8'));
// 下一批新卡的草稿(docs/default_card_templates.md §6):只在 --validate-only 时检查,部署时不读。
const draftsPath = path.resolve(here, '..', 'firestore', 'card_template_drafts.json');
// 官方牌组:不部署,但每次都检查(它引用正式卡的 id)。
const decksPath = path.resolve(here, '..', 'firestore', 'deck_templates.json');

const REQUIRED = ['id', 'name', 'type', 'ablyActionId', 'defaultDurationSec'];
// 卡名的语言键,与 App 的 AppLocale.tag(lib/core/l10n/app_locale.dart)一致;只加不改。
const NAME_LANGUAGES = ['en', 'ja', 'zh-Hans', 'zh-Hant'];
// 旧版 App 只认 name(简体中文),所以 names 里的简体中文必须和它一样。
const LEGACY_NAME_LANGUAGE = 'zh-Hans';
// 场景标签的词表(docs/default_card_templates.md §2b):不重复的非空字符串;卡上的 tags 只能取这里的值。
if (
  !Array.isArray(tagVocabulary) ||
  tagVocabulary.length === 0 ||
  tagVocabulary.some((tag) => typeof tag !== 'string' || tag.trim() === '') ||
  new Set(tagVocabulary).size !== tagVocabulary.length
) {
  throw new Error('card_templates.json 顶层的 tagVocabulary 必须是不重复的非空字符串数组');
}

// 正式卡与草稿共用的检查;where 是报错时的称呼(模板 / 草稿)。
function checkCard(t, where) {
  for (const key of REQUIRED) {
    if (t[key] === undefined || t[key] === '') {
      throw new Error(`${where} ${t.id ?? '?'} 缺少字段 ${key}`);
    }
  }
  if (!Number.isInteger(t.defaultDurationSec) || t.defaultDurationSec <= 0) {
    throw new Error(`${where} ${t.id} 的 defaultDurationSec 必须是正整数`);
  }
  const names = t.names;
  if (names === null || typeof names !== 'object' || Array.isArray(names)) {
    throw new Error(`${where} ${t.id} 缺少字段 names(按语言键取的卡名)`);
  }
  for (const lang of NAME_LANGUAGES) {
    const value = names[lang];
    if (typeof value !== 'string' || value.trim() === '') {
      throw new Error(`${where} ${t.id} 的 names 缺少语言 ${lang}(必须是非空字符串)`);
    }
  }
  if (names[LEGACY_NAME_LANGUAGE] !== t.name) {
    throw new Error(
      `${where} ${t.id} 的 names["${LEGACY_NAME_LANGUAGE}"](${names[LEGACY_NAME_LANGUAGE]})必须与 name(${t.name})相同`,
    );
  }
  // 场景标签:必须有(没有就写 []),只能取词表里的值,不重复,按词表顺序。
  if (!Array.isArray(t.tags)) {
    throw new Error(`${where} ${t.id} 缺少字段 tags(没有标签就写 [])`);
  }
  let previous = -1;
  for (const tag of t.tags) {
    const index = tagVocabulary.indexOf(tag);
    if (index < 0) {
      throw new Error(`${where} ${t.id} 的标签 ${tag} 不在 tagVocabulary 里`);
    }
    if (index <= previous) {
      throw new Error(
        `${where} ${t.id} 的 tags 有重复或没按词表顺序(${tagVocabulary.join(' / ')})`,
      );
    }
    previous = index;
  }
}

const ids = new Set();
for (const t of templates) {
  checkCard(t, '模板');
  if (ids.has(t.id)) throw new Error(`重复 id: ${t.id}`);
  ids.add(t.id);
  if (t.draft !== undefined) {
    throw new Error(`模板 ${t.id} 带着草稿字段 draft:转正时要删掉`);
  }
}

// 官方牌组(firestore/deck_templates.json,docs/default_card_templates.md §4):随 App 打包,不部署;
// 但它引用正式卡的 id,所以每次(包括部署前)都检查,免得删卡、改 id 时把牌组弄坏。
const EQUIPMENT_NOT_IN_DECKS = ['dumbbell', 'rope'];
let deckCount = 0;
{
  let decksRaw;
  try {
    decksRaw = await readFile(decksPath, 'utf8');
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
  }
  if (decksRaw !== undefined) {
    const { decks } = JSON.parse(decksRaw);
    if (!Array.isArray(decks) || decks.length === 0) {
      throw new Error('deck_templates.json 缺少 decks 数组');
    }
    const byId = new Map(templates.map((t) => [t.id, t]));
    const deckIds = new Set();
    const deckNames = new Map(NAME_LANGUAGES.map((lang) => [lang, new Set()]));
    for (const deck of decks) {
      const where = `牌组 ${deck.id ?? '?'}`;
      if (typeof deck.id !== 'string' || deck.id.trim() === '') {
        throw new Error('deck_templates.json 里有牌组缺少 id');
      }
      if (deckIds.has(deck.id)) throw new Error(`重复牌组 id: ${deck.id}`);
      deckIds.add(deck.id);
      const names = deck.names;
      if (names === null || typeof names !== 'object' || Array.isArray(names)) {
        throw new Error(`${where} 缺少字段 names(按语言键取的牌组名)`);
      }
      for (const lang of NAME_LANGUAGES) {
        const value = names[lang];
        if (typeof value !== 'string' || value.trim() === '') {
          throw new Error(`${where} 的 names 缺少语言 ${lang}(必须是非空字符串)`);
        }
        if (deckNames.get(lang).has(value)) {
          throw new Error(`${where} 的 ${lang} 名「${value}」与别的牌组重名`);
        }
        deckNames.get(lang).add(value);
      }
      if (names[LEGACY_NAME_LANGUAGE] !== deck.name) {
        throw new Error(`${where} 的 names["${LEGACY_NAME_LANGUAGE}"] 必须与 name 相同`);
      }
      if (typeof deck.seed !== 'boolean') {
        throw new Error(`${where} 缺少字段 seed(true = 播种给新用户)`);
      }
      if (!Array.isArray(deck.cardIds) || deck.cardIds.length === 0) {
        throw new Error(`${where} 的 cardIds 必须是非空数组`);
      }
      for (const cardId of deck.cardIds) {
        const card = byId.get(cardId);
        if (!card) {
          throw new Error(`${where} 用了不存在的卡 ${cardId}(只能用 card_templates.json 里的正式卡)`);
        }
        if (EQUIPMENT_NOT_IN_DECKS.includes(card.equipment)) {
          throw new Error(`${where} 里的 ${cardId} 要器械(${card.equipment}):官方牌组不放要哑铃 / 跳绳的卡`);
        }
      }
    }
    if (!decks.some((deck) => deck.seed)) {
      throw new Error('deck_templates.json 里至少要有一副 seed 为 true 的牌组(新用户的默认手牌)');
    }
    deckCount = decks.length;
  }
}

if (validateOnly) {
  let draftCount = 0;
  let draftsRaw;
  try {
    draftsRaw = await readFile(draftsPath, 'utf8');
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
  }
  if (draftsRaw !== undefined) {
    const { drafts } = JSON.parse(draftsRaw);
    if (!Array.isArray(drafts)) throw new Error('card_template_drafts.json 缺少 drafts 数组');
    const draftIds = new Set();
    for (const t of drafts) {
      checkCard(t, '草稿');
      if (ids.has(t.id)) throw new Error(`草稿 ${t.id} 与已有模板的 id 冲突`);
      if (draftIds.has(t.id)) throw new Error(`重复草稿 id: ${t.id}`);
      draftIds.add(t.id);
      const plan = t.draft?.motionPlan;
      if (typeof plan !== 'string' || plan.trim() === '') {
        throw new Error(`草稿 ${t.id} 缺少 draft.motionPlan(专属动作怎么做)`);
      }
    }
    draftCount = drafts.length;
  }
  console.log(
    `ok: ${templates.length} 张模板${draftCount ? ` + ${draftCount} 张草稿` : ''}${deckCount ? ` + ${deckCount} 副官方牌组` : ''}通过检查(未连线上)`,
  );
  process.exit(0);
}

// 到这里才加载 firebase-admin:--validate-only 不需要装依赖。
const { initializeApp, applicationDefault } = await import('firebase-admin/app');
const { getFirestore } = await import('firebase-admin/firestore');

initializeApp({ credential: applicationDefault(), projectId });
const db = getFirestore();
const col = db.collection('card_templates');

const existing = new Map();
for (const doc of (await col.get()).docs) existing.set(doc.id, doc.data());

let created = 0;
let updated = 0;
const batch = db.batch();
for (const t of templates) {
  const { id, ...data } = t;
  const before = existing.get(id);
  if (!before) created++;
  else if (JSON.stringify(before) !== JSON.stringify(data)) updated++;
  else continue;
  console.log(`${before ? 'update' : 'create'} card_templates/${id} (${t.name})`);
  if (!dryRun) batch.set(col.doc(id), data);
}

let deleted = 0;
for (const id of existing.keys()) {
  if (ids.has(id)) continue;
  if (!prune) {
    console.log(`keep   card_templates/${id}(不在 JSON 里;--prune 才删除)`);
    continue;
  }
  deleted++;
  console.log(`delete card_templates/${id}`);
  if (!dryRun) batch.delete(col.doc(id));
}

if (!dryRun) await batch.commit();
console.log(
  `${dryRun ? '[dry-run] ' : ''}done: ${created} created, ${updated} updated, ${deleted} deleted, ${templates.length} in JSON, ${existing.size} were online`,
);
