#!/usr/bin/env node
// PRE-COMMIT SECRET SCANNER v3 — Node.js (NEW — from ECC research)
// Runs before every git commit via Bash hook detection
// Scans staged files for API keys, tokens, secrets

let input = '';
process.stdin.on('data', chunk => input += chunk);
process.stdin.on('end', () => {
  const { execSync } = require('child_process');
  const path = require('path');
  
  let toolInput = {};
  try { toolInput = JSON.parse(input); } catch (e) { process.exit(0); }
  
  const toolName = toolInput.tool_name || '';
  const ti = toolInput.tool_input || {};
  
  // Only run on git commit commands
  if (toolName !== 'Bash') { process.exit(0); }
  const cmd = (ti.command || '').trim();
  if (!cmd.match(/git\s+commit/)) { process.exit(0); }
  
  // Scan staged files for secrets
  let stagedFiles = [];
  try {
    const staged = execSync('git diff --cached --name-only 2>/dev/null', { encoding: 'utf8', stdio: ['pipe','pipe','pipe'] }).trim();
    stagedFiles = staged.split('\n').filter(f => f.trim());
  } catch (e) { process.exit(0); }
  
  // Secret patterns to detect
  const secretPatterns = [
    { name: 'AWS Access Key', pattern: /AKIA[0-9A-Z]{16}/ },
    { name: 'AWS Secret Key', pattern: /aws_secret_access_key\s*=\s*[^\s]{40}/ },
    { name: 'Generic API Key', pattern: /api[_-]?key\s*[=:]\s*['"]?[a-zA-Z0-9]{20,}['"]?/i },
    { name: 'Generic Secret', pattern: /secret[_-]?key\s*[=:]\s*['"]?[a-zA-Z0-9]{20,}['"]?/i },
    { name: 'Private Key', pattern: /-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY/ },
    { name: 'JWT Token', pattern: /eyJ[A-Za-z0-9-_=]+\.[A-Za-z0-9-_=]+\.?[A-Za-z0-9-_.+/=]*/ },
    { name: 'Anthropic API Key', pattern: /sk-ant-[a-zA-Z0-9-_]{20,}/ },
    { name: 'OpenAI API Key', pattern: /sk-[a-zA-Z0-9]{48}/ },
    { name: 'GitHub Token', pattern: /gh[pousr]_[A-Za-z0-9_]{36,}/ },
    { name: 'Stripe Key', pattern: /sk_(live|test)_[a-zA-Z0-9]{24,}/ },
    { name: 'Database URL with password', pattern: /[a-z]+:\/\/[^:]+:[^@]{8,}@/ },
    { name: 'Hardcoded password', pattern: /password\s*=\s*['"][^'"]{8,}['"]/ },
  ];
  
  const found = [];
  const { readFileSync, existsSync } = require('fs');
  
  for (const file of stagedFiles) {
    // Skip binary files, node_modules, .env.example
    if (file.match(/\.(png|jpg|gif|pdf|zip|exe|dll|so)$/) || 
        file.includes('node_modules') ||
        file.includes('.env.example') ||
        file.includes('.env.sample')) continue;
    
    if (!existsSync(file)) continue;
    
    let content = '';
    try { content = readFileSync(file, 'utf8'); } catch (e) { continue; }
    
    for (const { name, pattern } of secretPatterns) {
      if (pattern.test(content)) {
        const lines = content.split('\n');
        const lineNum = lines.findIndex(l => pattern.test(l)) + 1;
        found.push({ file, name, line: lineNum });
      }
    }
  }
  
  if (found.length > 0) {
    process.stderr.write('\n🚨 BLOCKED: Potential secrets detected in staged files!\n\n');
    for (const { file, name, line } of found) {
      process.stderr.write(`  ❌ ${name} — ${file}:${line}\n`);
    }
    process.stderr.write('\nFix: Remove secrets, use env variables instead.\n');
    process.stderr.write('To bypass (NOT recommended): git commit --no-verify\n\n');
    process.exit(2);
  }
  
  process.exit(0);
});
