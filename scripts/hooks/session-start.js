#!/usr/bin/env node
// SESSION-START HOOK v3 — Node.js (Windows/Mac/Linux)
// Replaces session-start.sh — identical behavior, cross-platform
// Runs at start of every Claude Code session

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const PROFILE = process.env.HARNESS_HOOK_PROFILE || process.env.ECC_HOOK_PROFILE || 'standard';
if (PROFILE === 'minimal') process.exit(0);

const cwd = process.cwd();
const sep = '━'.repeat(48);

console.log('');
console.log(sep);
console.log('  WOVLAB HARNESS v3.0 — SESSION START');
console.log(`  Profile: ${PROFILE} | Dir: ${path.basename(cwd)}`);
console.log(sep);

// ── Git state ─────────────────────────────────────────────────
try {
  const branch = execSync('git branch --show-current 2>/dev/null || echo unknown', { encoding: 'utf8', stdio: ['pipe','pipe','pipe'] }).trim();
  const dirty = execSync('git status --short 2>/dev/null | wc -l', { encoding: 'utf8', stdio: ['pipe','pipe','pipe'] }).trim();
  console.log(`  Git: ${branch} [${dirty} uncommitted]`);
} catch (e) {
  console.log('  Git: no repository');
}

// ── STATUS.md check + auto-restore ───────────────────────────
const statusPath = path.join(cwd, 'STATUS.md');
const backupDir = path.join(cwd, '.claude', 'status-backups');

if (fs.existsSync(statusPath)) {
  const content = fs.readFileSync(statusPath, 'utf8');
  const lines = content.split('\n').length;
  
  // Extract NOW section
  let nowTask = 'see STATUS.md';
  const nowMatch = content.match(/###.*NOW.*\n([\s\S]*?)(?=###|$)/);
  if (nowMatch) nowTask = nowMatch[1].trim().split('\n')[0] || 'see STATUS.md';
  
  console.log(`  Status: ${lines} lines | Now: ${nowTask}`);
  if (lines > 50) console.log(`  ⚠ STATUS.md bloated (${lines} lines) — compact after this task`);
} else {
  // Try restore from backup
  if (fs.existsSync(backupDir)) {
    const backups = fs.readdirSync(backupDir)
      .filter(f => f.startsWith('STATUS-') && f.endsWith('.md'))
      .sort().reverse();
    
    if (backups.length > 0) {
      const latest = path.join(backupDir, backups[0]);
      fs.copyFileSync(latest, statusPath);
      console.log(`  ✅ STATUS.md restored from backup: ${backups[0]}`);
    } else {
      console.log('  ⚠ No STATUS.md — run /scan');
    }
  } else {
    console.log('  ⚠ No STATUS.md — run /scan');
  }
}

// ── Scout check ──────────────────────────────────────────────
const scoutDir = path.join(cwd, '.scout');
if (fs.existsSync(scoutDir)) {
  const ready = fs.readdirSync(scoutDir).filter(f => f.endsWith('.md')).length;
  const stale = fs.readdirSync(scoutDir).filter(f => f.endsWith('.tmp')).length;
  if (ready > 0) console.log(`  Scouts: ${ready} brief(s) ready`);
  if (stale > 0) console.log(`  ⚠ ${stale} stale .tmp scout(s) — run: rm .scout/*.tmp`);
}

// ── Inject last 3 memory files ────────────────────────────────
const memDir = path.join(cwd, '.claude', 'memory');
if (fs.existsSync(memDir)) {
  const memFiles = fs.readdirSync(memDir)
    .filter(f => f.endsWith('.md'))
    .sort().reverse()
    .slice(0, 3);
  
  if (memFiles.length > 0) {
    console.log('');
    console.log('  📋 Session memory (last 3):');
    for (const f of memFiles) {
      console.log(`  ── ${f} ──`);
      const content = fs.readFileSync(path.join(memDir, f), 'utf8');
      console.log(content);
      console.log('');
    }
  }
}

console.log(sep);
console.log('  /activate → re-inject harness anytime');
console.log(sep);
console.log('');
