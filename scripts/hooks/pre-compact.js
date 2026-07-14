#!/usr/bin/env node
// PRE-COMPACT HOOK v3 — Node.js (NEW — from ECC research)
// Runs BEFORE Claude Code compacts the context window
// Saves critical state so nothing is lost during compaction

const fs = require('fs');
const path = require('path');

const PROFILE = process.env.HARNESS_HOOK_PROFILE || process.env.ECC_HOOK_PROFILE || 'standard';
if (PROFILE === 'minimal') process.exit(0);

const cwd = process.cwd();
const now = new Date();
const TIMESTAMP = now.toISOString().replace(/[:.]/g, '-').slice(0, 19);

// ── Read current state ────────────────────────────────────────
const statusPath = path.join(cwd, 'STATUS.md');
const scoutDir = path.join(cwd, '.scout');
const precompactDir = path.join(cwd, '.claude', 'pre-compact-snapshots');

fs.mkdirSync(precompactDir, { recursive: true });

// Snapshot STATUS.md before compaction
if (fs.existsSync(statusPath)) {
  const snapshot = {
    timestamp: TIMESTAMP,
    reason: 'pre-compact',
    status_md: fs.readFileSync(statusPath, 'utf8'),
    scout_briefs: []
  };
  
  // Save scout briefs too — they might get lost
  if (fs.existsSync(scoutDir)) {
    const briefs = fs.readdirSync(scoutDir).filter(f => f.endsWith('.md'));
    for (const brief of briefs) {
      snapshot.scout_briefs.push({
        name: brief,
        content: fs.readFileSync(path.join(scoutDir, brief), 'utf8')
      });
    }
  }
  
  const snapshotFile = path.join(precompactDir, `snapshot-${TIMESTAMP}.json`);
  fs.writeFileSync(snapshotFile, JSON.stringify(snapshot, null, 2));
  
  // Also backup STATUS.md immediately
  const backupDir = path.join(cwd, '.claude', 'status-backups');
  fs.mkdirSync(backupDir, { recursive: true });
  fs.copyFileSync(statusPath, path.join(backupDir, `STATUS-pre-compact-${TIMESTAMP}.md`));
  
  // Prune snapshots to last 3
  const allSnapshots = fs.readdirSync(precompactDir).filter(f => f.endsWith('.json')).sort().reverse();
  allSnapshots.slice(3).forEach(f => fs.unlinkSync(path.join(precompactDir, f)));
  
  process.stderr.write(`[Harness] Pre-compact: STATUS.md + ${snapshot.scout_briefs.length} scout brief(s) saved\n`);
  
  // Inject recovery instructions into context
  const recovery = `
## ⚡ COMPACTION RECOVERY NOTE
Context was just compacted. Your state has been preserved.

To recover:
1. Read STATUS.md — your current task and queue are there
2. Check .scout/ folder for ready scout briefs  
3. Pre-compact snapshot: .claude/pre-compact-snapshots/${path.basename(snapshotFile)}

Resume with: "Continuing from: [NOW task in STATUS.md]"
Do NOT ask what to do — read STATUS.md and continue.
`;
  
  process.stdout.write(recovery);
}

process.exit(0);
