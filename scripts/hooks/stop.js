#!/usr/bin/env node
// STOP HOOK v3 — Node.js (Windows/Mac/Linux)
// Replaces stop.sh — captures real session data, backs up STATUS.md
// Runs at end of every Claude Code session

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');
const crypto = require('crypto');

const PROFILE = process.env.HARNESS_HOOK_PROFILE || process.env.ECC_HOOK_PROFILE || 'standard';
if (PROFILE === 'minimal') process.exit(0);

const cwd = process.cwd();
const now = new Date();
const TIMESTAMP = now.toISOString().replace(/[:.]/g, '-').slice(0, 19);
const PROJECT = path.basename(cwd);

// ── Setup dirs ────────────────────────────────────────────────
const memDir = path.join(cwd, '.claude', 'memory');
const backupDir = path.join(cwd, '.claude', 'status-backups');
fs.mkdirSync(memDir, { recursive: true });
fs.mkdirSync(backupDir, { recursive: true });

// ── Capture git context ───────────────────────────────────────
let branch = 'no-git', recentCommits = 'no git history', changedFiles = 'none', uncommitted = 0;
try {
  branch = execSync('git branch --show-current 2>/dev/null', { encoding: 'utf8', stdio: ['pipe','pipe','pipe'] }).trim() || 'unknown';
  recentCommits = execSync('git log --oneline -5 2>/dev/null', { encoding: 'utf8', stdio: ['pipe','pipe','pipe'] }).trim() || 'no commits yet';
  changedFiles = execSync('git diff HEAD --name-only 2>/dev/null', { encoding: 'utf8', stdio: ['pipe','pipe','pipe'] }).trim().split('\n').slice(0, 10).join(', ') || 'none';
  uncommitted = parseInt(execSync('git status --short 2>/dev/null | wc -l', { encoding: 'utf8', stdio: ['pipe','pipe','pipe'] }).trim()) || 0;
} catch (e) {}

// ── Parse STATUS.md with fence-aware awk-equivalent ──────────
let statusNow = '[STATUS.md not found]';
let statusQueue = '[empty]';
let statusBlocked = 'none';
let lastAdr = 'none this session';

const statusPath = path.join(cwd, 'STATUS.md');
if (fs.existsSync(statusPath)) {
  const status = fs.readFileSync(statusPath, 'utf8');
  const lines = status.split('\n');
  
  // Fence-aware section extractor
  function extractSection(lines, startPattern, stopPattern) {
    let inFence = false, inSection = false, result = [];
    for (const line of lines) {
      if (line.startsWith('```')) { inFence = !inFence; continue; }
      if (inFence) continue;
      if (startPattern.test(line)) { inSection = true; continue; }
      if (inSection && stopPattern.test(line)) break;
      if (inSection) result.push(line);
    }
    return result.filter(l => l.trim()).slice(0, 5).join(' ').trim();
  }
  
  statusNow = extractSection(lines, /^###.*NOW/, /^###/) || '[could not extract]';
  statusQueue = lines.filter(l => !l.match(/^```/) && l.match(/^\- \[/)).slice(0, 8).join('|') || '[empty]';
  statusBlocked = extractSection(lines, /^##.*Blocked/, /^## [^⚠]/) || 'none';
}

// ── Fence-aware ADR extraction ────────────────────────────────
const decisionsPath = path.join(cwd, 'DECISIONS.md');
if (fs.existsSync(decisionsPath)) {
  const decisions = fs.readFileSync(decisionsPath, 'utf8');
  let inFence = false;
  for (const line of decisions.split('\n')) {
    if (line.startsWith('```')) { inFence = !inFence; continue; }
    if (!inFence && line.match(/^## ADR-/)) lastAdr = line.trim();
  }
}

// ── Scout state ───────────────────────────────────────────────
let scoutState = 'pipeline not started';
const scoutDir = path.join(cwd, '.scout');
if (fs.existsSync(scoutDir)) {
  const files = fs.readdirSync(scoutDir);
  const ready = files.filter(f => f.endsWith('.md')).length;
  const stale = files.filter(f => f.endsWith('.tmp')).length;
  scoutState = `${ready} ready briefs | ${stale} stale .tmp`;
}

// ── Write memory file ─────────────────────────────────────────
const summaryFile = path.join(memDir, `${TIMESTAMP}.md`);
const content = `# Session Memory — ${TIMESTAMP}
Project: ${PROJECT} | Branch: ${branch}

## Current Task (NOW)
${statusNow}

## Queue Remaining
${statusQueue}

## Blocked
${statusBlocked}

## Git State
Recent commits: ${recentCommits}
Uncommitted files: ${uncommitted} | Changed: ${changedFiles}

## Last Decision
${lastAdr}

## Scout Pipeline
${scoutState}

## Next session: Read STATUS.md → resume NOW → check .scout/ for ready briefs
`;

fs.writeFileSync(summaryFile, content);

// ── Prune to 10 memory files ──────────────────────────────────
const allMem = fs.readdirSync(memDir).filter(f => f.endsWith('.md')).sort().reverse();
allMem.slice(10).forEach(f => fs.unlinkSync(path.join(memDir, f)));

// ── Backup STATUS.md ──────────────────────────────────────────
if (fs.existsSync(statusPath)) {
  const backupFile = path.join(backupDir, `STATUS-${TIMESTAMP}.md`);
  fs.copyFileSync(statusPath, backupFile);
  
  // Prune to 5 backups
  const allBackups = fs.readdirSync(backupDir).filter(f => f.endsWith('.md')).sort().reverse();
  allBackups.slice(5).forEach(f => fs.unlinkSync(path.join(backupDir, f)));
}

// ── Governance log ────────────────────────────────────────────
const govPath = path.join(cwd, '.claude', 'governance.jsonl');
const govEntry = JSON.stringify({
  timestamp: TIMESTAMP,
  project: PROJECT,
  branch,
  session_end: true,
  uncommitted,
  tasks_queued: (statusQueue.match(/\- \[ \]/g) || []).length
});
fs.appendFileSync(govPath, govEntry + '\n');

// ── Observations (strict mode) ────────────────────────────────
if (PROFILE === 'strict') {
  const obsPath = path.join(cwd, '.claude', 'observations.jsonl');
  const tasksDone = (fs.existsSync(statusPath) ? fs.readFileSync(statusPath, 'utf8') : '').split('\n').filter(l => l.match(/^✅|^\- \[x\]/)).length;
  const tasksRem = (fs.existsSync(statusPath) ? fs.readFileSync(statusPath, 'utf8') : '').split('\n').filter(l => l.match(/^\- \[ \]/)).length;
  const obsEntry = JSON.stringify({ timestamp: TIMESTAMP, project: PROJECT, branch, tasks_done: tasksDone, tasks_remaining: tasksRem, uncommitted });
  fs.appendFileSync(obsPath, obsEntry + '\n');
}

console.log(`✅ Session captured → ${path.relative(cwd, summaryFile)} (STATUS.md backed up)`);
