import {compile,toFile} from '../tools/agent/script.mjs'
import {mkdirSync,writeFileSync,existsSync} from 'node:fs'
import {spawnSync} from 'node:child_process'
import {resolve} from 'node:path'
const [out,name,size,seq,bin='build/motion-check/shivworks.app/Contents/MacOS/shivworks']=process.argv.slice(2)
const dir=resolve('cook',out)
const {events,frames}=compile(seq)
mkdirSync(dir,{recursive:true})
const file=dir+'/'+name
writeFileSync(file+'.txt',toFile(events,seq))
const save=resolve('build/motion-check/save',out,name)
mkdirSync(save,{recursive:true})
const started=performance.now()
const p=spawnSync(resolve(bin),[],{env:{...process.env,BONES_HEADLESS:'1',BONES_SIZE:size,BONES_FRAMES:String(frames),BONES_FAST:'1000',BONES_SAVE:save,BONES_SCRIPT:file+'.txt',BONES_SHOT:file+'.png',BONES_ASSETS:resolve('games/shivworks/assets')},encoding:'utf8',timeout:90000})
writeFileSync(file+'.log',p.stdout+'\n'+p.stderr)
console.log(name,frames,p.status,Math.round(performance.now()-started)+'ms')
if(p.status!==0 || !existsSync(file+'.png')){console.log(p.stderr?.slice(-500));process.exit(1)}
