const path = require('node:path');
const os = require('node:os');
const fs = require('node:fs');
const assert = require('node:assert/strict');
const {execFileSync,spawn} = require('node:child_process');
const file = path.join(os.homedir(),'.cursor','mcp.json');
const config = JSON.parse(fs.readFileSync(file,'utf8'));
const {command,args} = config.mcpServers['video-montage'];
const doctor = JSON.parse(execFileSync(command,[...args,'doctor'],{encoding:'utf8'}));
assert(doctor.ready,JSON.stringify(doctor));
assert(fs.existsSync(file + '.bak'));
const dir = path.dirname(command);
const info = JSON.parse(fs.readFileSync(path.join(dir,'runtime.json')));
assert.equal(info.arch,process.arch);
assert.equal(info.platform,process.platform);
const server = spawn(command,args,{stdio:['pipe','pipe','inherit']});
const timeout = setTimeout(()=>{server.kill();throw Error('MCP timed out')},60000);
function send(id,method,params) {
  server.stdin.write(JSON.stringify({jsonrpc:'2.0',id,method,params})+'\n');
}
require('node:readline').createInterface({input:server.stdout}).on('line',line=>{
  const msg = JSON.parse(line);
  assert(!msg.error,JSON.stringify(msg.error));
  if (msg.id === 1) {
    send(undefined,'notifications/initialized',{});
    send(2,'tools/call',{name:'start',arguments:{}});
  }
  if (msg.id === 2) {
    const start=JSON.parse(msg.result.content[0].text);
    assert(start.ready && start.modules.local && !start.modules.api);
    assert.equal(start.studio.templates.length,7);
    assert.equal(start.studio.guides.length,6);
    assert(start.studio.ready);
    clearTimeout(timeout);
    server.stdin.end();
    console.log('Verified local MCP from public release',info.platform,info.arch);
  }
});
send(1,'initialize',{protocolVersion:'2025-03-26',capabilities:{},clientInfo:{name:'release-check',version:'1'}});
