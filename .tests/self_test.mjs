// Checks the validator without requiring Fengari or touching the mod root.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';
const filename=fileURLToPath(new URL('./validate_and_test.mjs',import.meta.url));
const source=fs.readFileSync(filename,'utf8');
const prefix=source.slice(0,source.indexOf('let manifest, keys, sources, fengari;'))
  .replace(/^import .*;\r?\n/gm,'').replaceAll('import.meta.url',JSON.stringify(new URL('./validate_and_test.mjs',import.meta.url).href));
vm.runInNewContext(prefix+String.raw`
  assert.deepEqual(strictJSON('{"a":[1,true,null,{"b":"x"}]}').a[3].b,'x');
  for(const s of ['{"a":1,"a":2}','{"a":1,"\\u0061":2}','{"a":1,}','[1,]','{} false','/*comment*/{}']) assert.throws(()=>strictJSON(s),s);
  const valid={manifestVersion:1,id:'valid-mod',name:'Valid',version:'1.0.0',permissions:['scripts'],settings:[
    {key:'starting_era',type:'enum',label:'Era',default:'1950',options:['1935','1950','1958','1980'].map(value=>({value,label:value}))},
    {key:'timeline_pace',type:'enum',label:'Pace',default:'casual',options:['arcade','casual','standard','realistic'].map(value=>({value,label:value}))},
    ...['enable_retirement','post_news','unlock_all'].map(key=>({key,type:'bool',label:key,default:false}))
  ]};
  manifestSemantics(valid);
  for(const change of [m=>m.settings.push(m.settings[0]),m=>m.settings[0].default='wrong',m=>m.version='1000001.0.0',m=>m.permissions.push('ui-replace'),m=>m.name=' ',m=>m.description='é'.repeat(4001)]) {
    const m=structuredClone(valid); change(m); assert.throws(()=>manifestSemantics(m));
  }
  const fixture=fs.mkdtempSync(path.join(here,'.selftest-'));
  try {
    fs.mkdirSync(path.join(fixture,'scripts')); fs.writeFileSync(path.join(fixture,'scripts','valid.lua'),'return {}');
    fs.mkdirSync(path.join(fixture,'.ignored')); fs.writeFileSync(path.join(fixture,'.ignored','not allowed!'),'ignored');
    hygiene(fixture);
    fs.writeFileSync(path.join(fixture,'unknown.txt'),'x'); assert.throws(()=>hygiene(fixture)); fs.unlinkSync(path.join(fixture,'unknown.txt'));
    fs.writeFileSync(path.join(fixture,'scripts','bad name.lua'),'x'); assert.throws(()=>hygiene(fixture)); fs.unlinkSync(path.join(fixture,'scripts','bad name.lua'));
    const utf=path.join(fixture,'.utf');
    fs.writeFileSync(utf,Buffer.from([0xef,0xbb,0xbf,0x7b,0x7d])); assert.throws(()=>utf8(utf));
    fs.writeFileSync(utf,Buffer.from([0xc3,0x28])); assert.throws(()=>utf8(utf));
    fs.writeFileSync(utf,'{"a":"é"}'); assert.equal(utf8(utf),'{"a":"é"}');
  } finally {
    assert(path.resolve(fixture).startsWith(path.resolve(here)+path.sep));
    fs.rmSync(fixture,{recursive:true,force:true});
  }
  console.log('PASS validator self-tests (JSON, semantic constraints, hygiene, UTF-8)');
`,{assert,fs,path,fileURLToPath,createRequire,TextDecoder,Buffer,console,process,structuredClone});
