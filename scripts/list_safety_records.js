#!/usr/bin/env node
/**
 * 开发者查看举报与屏蔽记录(change add-block-user,design.md §8)。
 *
 * 审核期望举报在 24 小时内处理、屏蔽要让开发者知道。上线期间每天跑一次:
 *   - 最近 N 天的举报(客户端读不到 `reports`,只有管理端凭证能读)
 *   - 被屏蔽的账号,按屏蔽他的人数从多到少;达到 --min-blockers 的标出来
 *
 * 只读,不改任何数据。发现问题账号后,在 Firebase console → Authentication 里停用。
 *
 * 凭证(二选一,都不进仓库):
 *   - `gcloud auth application-default login`(用有项目权限的 Google 账号)
 *   - 或 GOOGLE_APPLICATION_CREDENTIALS=keys/<service-account>.json(/keys/ 已 gitignore)
 *
 * 用法(先 `cd functions && npm ci`,脚本用那里装好的 firebase-admin):
 *   node scripts/list_safety_records.js [--days 7] [--min-blockers 2] [--project cofit-lmdyd]
 *
 * 输出里有账号标识与举报原文,只在本机看,不要贴到公开的地方。
 */
const path = require('path');
const { createRequire } = require('module');

const requireFromFunctions = createRequire(
  path.join(__dirname, '..', 'functions', 'package.json'),
);
const { initializeApp, applicationDefault } = requireFromFunctions('firebase-admin/app');
const { getFirestore, Timestamp } = requireFromFunctions('firebase-admin/firestore');

function parseArgs(argv) {
  const args = { days: 7, minBlockers: 2, project: 'cofit-lmdyd' };
  for (let i = 0; i < argv.length; i++) {
    const value = argv[i + 1];
    if (argv[i] === '--days') args.days = Number(value);
    else if (argv[i] === '--min-blockers') args.minBlockers = Number(value);
    else if (argv[i] === '--project') args.project = value;
    else continue;
    i++;
  }
  if (!Number.isFinite(args.days) || args.days <= 0) throw new Error('--days must be a positive number');
  if (!Number.isFinite(args.minBlockers) || args.minBlockers < 1) {
    throw new Error('--min-blockers must be at least 1');
  }
  return args;
}

/** 纯函数:屏蔽记录 → 每个被屏蔽者被多少人屏蔽(从多到少,同数按 uid)。 */
function summarizeBlocks(blocks) {
  const byTarget = new Map();
  for (const { blockerId, blockedUid, roomId } of blocks) {
    const entry = byTarget.get(blockedUid) ?? { blockedUid, blockers: new Set(), rooms: new Set() };
    entry.blockers.add(blockerId);
    if (roomId) entry.rooms.add(roomId);
    byTarget.set(blockedUid, entry);
  }
  return [...byTarget.values()]
    .map((e) => ({ blockedUid: e.blockedUid, blockerCount: e.blockers.size, rooms: [...e.rooms].sort() }))
    .sort((a, b) => b.blockerCount - a.blockerCount || a.blockedUid.localeCompare(b.blockedUid));
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  // 模拟器不需要凭证;线上用应用默认凭证。
  initializeApp(
    process.env.FIRESTORE_EMULATOR_HOST
      ? { projectId: args.project }
      : { projectId: args.project, credential: applicationDefault() },
  );
  const db = getFirestore();
  const since = Timestamp.fromMillis(Date.now() - args.days * 24 * 3_600_000);

  const reports = await db.collection('reports').where('createdAt', '>=', since).orderBy('createdAt', 'desc').get();
  console.log(`\n== 举报:最近 ${args.days} 天 ${reports.size} 条 ==`);
  for (const doc of reports.docs) {
    const d = doc.data();
    const at = d.createdAt?.toDate?.().toISOString() ?? '?';
    console.log(`- ${at}  房间 ${d.roomId}  对象 ${d.targetUserId ?? '(房间本身)'}  举报人 ${d.reporterId}`);
    console.log(`    ${String(d.reason ?? '').replace(/\s+/g, ' ')}`);
  }

  // 所有用户的屏蔽名单(users/{uid}/blocks/{blockedUid});不带条件的集合组查询。
  const blocksSnap = await db.collectionGroup('blocks').get();
  const blocks = blocksSnap.docs.map((doc) => ({
    blockerId: doc.ref.parent.parent?.id ?? '?',
    blockedUid: doc.id,
    roomId: typeof doc.get('roomId') === 'string' ? doc.get('roomId') : null,
  }));
  const summary = summarizeBlocks(blocks);
  console.log(`\n== 屏蔽:共 ${blocks.length} 条,涉及 ${summary.length} 个被屏蔽的账号 ==`);
  for (const row of summary) {
    const flag = row.blockerCount >= args.minBlockers ? '⚠️ ' : '   ';
    const rooms = row.rooms.length ? `  房间 ${row.rooms.join(', ')}` : '';
    console.log(`${flag}${row.blockedUid}  被 ${row.blockerCount} 人屏蔽${rooms}`);
  }
  const flagged = summary.filter((r) => r.blockerCount >= args.minBlockers).length;
  console.log(`\n被 ${args.minBlockers} 人及以上屏蔽的账号:${flagged} 个。`);
}

if (require.main === module) {
  main().catch((error) => {
    console.error(error.message ?? error);
    process.exit(1);
  });
}

module.exports = { parseArgs, summarizeBlocks };
