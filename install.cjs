#!/usr/bin/env node
const { spawnSync } = require('node:child_process');
const path = require('node:path');
const client = process.argv[2] || 'setup';
if (!['setup','codex','claude','cursor','claude-desktop'].includes(client) || !['win32','darwin'].includes(process.platform)) {
  console.error('macOS or Windows required. Choose setup, codex, claude, cursor, or claude-desktop.');
  process.exit(2);
}
const profile = process.argv[3];
if (profile !== undefined && profile !== 'studio') {
  console.error('Optional profile: studio');
  process.exit(2);
}
const windows = process.platform === 'win32';
const shell = windows ? 'cmd.exe' : '/bin/bash';
const args = windows ? ['/d','/c','install.cmd'] : [path.join(__dirname,'install.sh')];
const result = spawnSync(shell, [...args,client,...(profile ? [profile] : [])],{stdio:'inherit',cwd:__dirname});
if (result.error) console.error(result.error.message);
process.exitCode = result.status ?? 1;
