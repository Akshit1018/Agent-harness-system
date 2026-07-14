#!/usr/bin/env node
// GOVERNANCE CAPTURE HOOK v3 — Node.js (NEW — from ECC research)
// Logs every file Claude writes/edits + reason
// Builds audit trail: .claude/governance.jsonl

let input = '';
process.stdin.on('data', chunk => input += chunk);
process.stdin.on('end', () => {
  const fs = require('fs');
  const path = require('path');
  
  const PROFILE = process.env.HARNESS_HOOK_PROFILE || process.env.ECC_HOOK_PROFILE || 'standard';
  if (PROFILE === 'minimal') { process.exit(0); }
  
  let toolInput = {};
  try { toolInput = JSON.parse(input); } catch (e) { process.exit(0); }
  
  const toolName = toolInput.tool_name || '';
  const ti = toolInput.tool_input || '';
  
  // Only log write/edit operations
  if (!['Write', 'Edit', 'MultiEdit', 'Bash'].includes(toolName)) { process.exit(0); }
  
  const cwd = process.cwd();
  const govPath = path.join(cwd, '.claude', 'governance.jsonl');
  
  const entry = {
    timestamp: new Date().toISOString(),
    tool: toolName,
    target: toolName === 'Bash' 
      ? (typeof ti === 'object' ? ti.command || '' : '').slice(0, 100)
      : (typeof ti === 'object' ? ti.file_path || ti.path || '' : ''),
    profile: PROFILE
  };
  
  // Don't log governance file itself (infinite loop)
  if (entry.target.includes('governance.jsonl')) { process.exit(0); }
  
  try {
    fs.mkdirSync(path.dirname(govPath), { recursive: true });
    fs.appendFileSync(govPath, JSON.stringify(entry) + '\n');
  } catch (e) {}
  
  process.exit(0);
});
