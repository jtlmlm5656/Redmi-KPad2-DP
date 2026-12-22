const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict')
const html=fs.readFileSync('suite/webroot/index.html','utf8')
const nodes={},ops=[]
let line='120 - 165 0 0 0'
const el=id=>nodes[id]??={classList:{toggle(){}},nextElementSibling:{},querySelectorAll:()=>[],setAttribute(k,v){this[k]=v},getAttribute(k){return this[k]}}
const ticks=[]
const window={ksu:{exec(cmd,opts,key){
 ops.push(cmd)
 window[key](0,cmd.includes('sync/control')?line:cmd.includes('draw.sh')?'on ready':'')
}}}
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],{
 window,document:{body:el('body'),getElementById:el,querySelectorAll:()=>[],addEventListener(){}},
 matchMedia:()=>({matches:true}),setInterval:f=>ticks.push(f),setTimeout,clearTimeout
})
const flush=()=>new Promise(r=>setImmediate(r))
;(async()=>{
 await flush()
 const sw=el('soloSwitch')
 assert.equal(sw.disabled,true)
 line='165 165 165 0 1 0'
 await ticks[1]()
 assert.equal(sw.disabled,false)
 line='- 165 165 2 1 0'
 await sw.onclick();await flush()
 assert(ops.some(x=>x.endsWith('solo.sh only')))
 assert.equal(el('inside').textContent,'关')
 assert.equal(el('outside').textContent,'165')
 assert.equal(sw['aria-checked'],'true')
 line='165 165 165 0 1 1'
 await sw.onclick();await flush()
 assert(ops.some(x=>x.endsWith('solo.sh both')))
 assert.equal(sw.disabled,true)
 assert.equal(el('inside').textContent,'165')
 console.log('Suite UI OK')
})()
