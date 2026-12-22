const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const html=fs.readFileSync(__dirname+'/module/webroot/index.html','utf8');
const nodes={};
for(const [,id] of html.matchAll(/id="([^"]+)"/g)){
 nodes[id]={setAttribute(k,v){this[k]=String(v)}, getAttribute(k){return this[k]}};
}
let data='0 0 0 0 1 0 0 165 0',last;
const window={ksu:{exec(cmd,opts,id){
 const op=cmd.split(' ').pop();
 if(op!=='status')last=op;
 window[id](0,data);
}}};
const ctx={document:{getElementById:id=>nodes[id]},window,setTimeout,clearTimeout,setInterval(){}};
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],ctx);
setImmediate(async()=>{
 assert.match(nodes.timing.textContent,/165 Hz/);
 assert.equal(nodes.solo.disabled,false);
 data='0 0 0 0 1 0 1 165 0';
 await nodes.solo.onclick();assert.equal(last,'only');
 assert.equal(nodes.master.disabled,true);
 data='0 0 0 0 1 0 2 165 0';await ctx.sync();
 assert.match(nodes.state.textContent,/已停扫/);
 await nodes.solo.onclick();assert.equal(last,'both');
 for(const d of ['0 0 0 0 0 0 0 0 0','1 1 0 1 1 0 0 165 0','0 0 0 0 1 0 0 165 1','invalid']){
  data=d;await ctx.sync();assert.equal(nodes.solo.disabled,true);
 }
 console.log('WebUI states OK');
});
