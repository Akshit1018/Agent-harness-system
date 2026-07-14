#!/usr/bin/env node
// PRE-TOOL-USE HOOK v3 — Node.js (Windows/Mac/Linux)
// Replaces pre-tool-use.sh
// Blocks: linter config edits, dangerous commands, slow installs

let input = '';
process.stdin.on('data', chunk => input += chunk);
process.stdin.on('end', () => {
  const PROFILE = process.env.HARNESS_HOOK_PROFILE || process.env.ECC_HOOK_PROFILE || 'standard';
  
  let toolInput = {};
  try { toolInput = JSON.parse(input); } catch (e) { process.exit(0); }
  
  const toolName = toolInput.tool_name || '';
  const ti = toolInput.tool_input || {};
  
  // ── Linter/config protection (Write + Edit) ──────────────────
  if (['Write', 'Edit', 'MultiEdit'].includes(toolName)) {
    const filePath = (ti.file_path || ti.path || '').toLowerCase();
    const protectedFiles = [
      '.eslintrc', 'eslint.config', 'ruff.toml', '.flake8',
      'tsconfig.json', 'pyrightconfig', '.stylelintrc', 
      'prettier.config', '.prettierrc', 'biome.json'
    ];
    
    if (protectedFiles.some(f => filePath.includes(f))) {
      process.stderr.write('BLOCKED: Modifying linter/tsconfig to bypass quality checks is not allowed.\nFix the code instead of weakening the quality gate.\n');
      process.exit(2);
    }
  }
  
  // ── Bash command checks ───────────────────────────────────────
  if (toolName === 'Bash') {
    const cmd = (ti.command || '').trim();
    
    // Slow install warning
    const slowCommands = ['npm install', 'pip install', 'cargo build', 'composer install', 'bundle install', 'yarn install', 'pnpm install'];
    const isSlow = slowCommands.some(s => cmd.includes(s));
    if (isSlow && PROFILE === 'strict') {
      process.stderr.write(`[Harness] Long-running command detected: ${cmd.split(' ').slice(0,3).join(' ')}\nConsider running in background or tmux if session might timeout.\n`);
      // Warning only — don't block
    }
    
    // Secret exfiltration patterns
    const exfilPatterns = [
      /curl\s+.*-d\s+@\.env/,
      /curl\s+.*--data.*\.env/,
    ];
    if (exfilPatterns.some(p => p.test(cmd))) {
      process.stderr.write('BLOCKED: Potential secret exfiltration detected.\n');
      process.exit(2);
    }
  }
  
  process.exit(0);
});
