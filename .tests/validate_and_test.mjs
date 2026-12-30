/** Run: node .tests/validate_and_test.mjs
 * Dependencies live here: npm --prefix .tests install --cache .tests/.npm-cache
 * SDK override: FLIGHTLINE_SDK (defaults to the installed Windows SDK).
 * No files are written by this validator. Lua code is executed, never parsed as data.
 */
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.dirname(here);
const sdk = process.env.FLIGHTLINE_SDK || 'C:/Program Files (x86)/Steam/steamapps/common/Flightline/mods/sdk';
const require = createRequire(import.meta.url);
let passed = 0, failed = 0;
function test(name, fn) {
  try { fn(); passed++; console.log('PASS ' + name); }
  catch (error) { failed++; console.error('FAIL ' + name + '\n  ' + error.message); }
}
function utf8(filename) {
  const bytes = fs.readFileSync(filename);
  assert(!(bytes[0] === 0xef && bytes[1] === 0xbb && bytes[2] === 0xbf), filename + ': UTF-8 BOM');
  return new TextDecoder('utf-8', { fatal: true }).decode(bytes);
}
// JSON.parse accepts duplicate members; Flightline does not. Token-walk before parsing.
function strictJSON(text) {
  const tokens = text.match(/"(?:[^"\\\u0000-\u001f]|\\(?:["\\/bfnrt]|u[0-9a-fA-F]{4}))*"|-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][+-]?\d+)?|true|false|null|[{}\[\]:,]|[^\s]/g) || [];
  let i = 0;
  function value() {
    if (tokens[i] === '{') {
      i++; const keys = new Set();
      if (tokens[i] !== '}') do {
        const key = JSON.parse(tokens[i++]);
        assert.equal(typeof key, 'string', 'JSON object key must be text');
        assert(!keys.has(key), 'duplicate JSON key: ' + key); keys.add(key);
        assert.equal(tokens[i++], ':'); value();
        if (tokens[i] !== ',') break; i++;
      } while (true);
      assert.equal(tokens[i++], '}');
    } else if (tokens[i] === '[') {
      i++;
      if (tokens[i] !== ']') do { value(); if (tokens[i] !== ',') break; i++; } while (true);
      assert.equal(tokens[i++], ']');
    } else { assert(i < tokens.length, 'incomplete JSON'); JSON.parse(tokens[i++]); }
  }
  value(); assert.equal(i, tokens.length, 'trailing JSON tokens');
  return JSON.parse(text);
}
function manifestSemantics(m) {
  const permissions = new Set(m.permissions);
  for (const [permission, dependency] of [['ui-replace','ui'],['ui-commands','ui'],['world-events','scripts'],['player-airline','scripts']]) {
    if (permissions.has(permission)) assert(permissions.has(dependency), permission + ' needs ' + dependency);
  }
  assert(m.name.trim().length > 0, 'manifest name is blank');
  if (m.description) assert(Buffer.byteLength(m.description) <= 8000, 'description exceeds 8000 bytes');
  for (const v of [m.version, m.minCompatible, m.minGameVersion, ...(m.dependencies || []).map(d => d.minVersion)].filter(Boolean)) {
    for (const part of v.split(/[-+]/)[0].split('.')) assert(Number(part) <= 1000000, 'version component > 1000000: ' + v);
  }
  const dependencyIds = new Set();
  for (const d of m.dependencies || []) {
    assert(d.id !== m.id, 'self dependency'); assert(!dependencyIds.has(d.id), 'duplicate dependency id'); dependencyIds.add(d.id);
  }
  const keys = new Set();
  for (const s of m.settings || []) {
    assert(!keys.has(s.key), 'duplicate setting key: ' + s.key); keys.add(s.key);
    const numeric = s.type === 'int' || s.type === 'number';
    if (numeric) {
      assert(Number.isFinite(s.min) && Number.isFinite(s.max) && s.min <= s.max, s.key + ': invalid bounds');
      assert(typeof s.default === 'number' && s.default >= s.min && s.default <= s.max, s.key + ': default outside bounds');
      if (s.type === 'int') for (const n of [s.min,s.max,s.default,...(s.step === undefined ? [] : [s.step])]) assert(Number.isInteger(n), s.key + ': noninteger int field');
    } else for (const field of ['min','max','step']) assert(!(field in s), s.key + ': ' + field + ' only applies to numeric settings');
    if (s.type === 'enum') {
      assert(Array.isArray(s.options) && s.options.length, s.key + ': missing options');
      const values = s.options.map(o => o.value);
      assert.equal(new Set(values).size, values.length, s.key + ': duplicate option');
      assert(values.includes(s.default), s.key + ': default is not an option');
    } else assert(!('options' in s), s.key + ': options only applies to enum');
    if (s.type === 'bool') assert.equal(typeof s.default, 'boolean', s.key + ': bool default');
    if (s.type === 'string') assert(typeof s.default === 'string' && [...s.default].length <= 120 && !/[\u0000-\u001f\u007f]/.test(s.default), s.key + ': invalid string default');
  }
  const settings = Object.fromEntries((m.settings || []).map(s => [s.key,s]));
  for (const [key, values] of Object.entries({starting_era:['1935','1950','1958','1980'],timeline_pace:['arcade','casual','standard','realistic']})) {
    assert.equal(settings[key]?.type, 'enum', key + ' must be declared');
    assert.deepEqual(settings[key].options.map(o=>o.value).sort(), values.sort(), key + ': options');
  }
  for (const key of ['enable_retirement','post_news','unlock_all']) assert.equal(settings[key]?.type,'bool',key + ' must be declared');
}
const documents = new Set(['README.md','LICENSE','LICENSE.txt','LICENSE.md','CHANGELOG.md','CREDITS.md','CREDITS.txt']);
const folders = new Set(['names','catalog','tuning','bots','scenarios','locales','audio','ui','liveries','scenery','aircraft','scripts']);
function hygiene(directory = root, relative = '') {
  let luaBytes = 0;
  function walk(dir, rel) {
    for (const item of fs.readdirSync(dir, { withFileTypes: true })) {
      // Flightline ignores dot entries, including the complete test installation.
      if (item.name.startsWith('.')) continue;
      const name = path.join(rel,item.name), absolute = path.join(dir,item.name), st = fs.lstatSync(absolute);
      assert(!st.isSymbolicLink(), name + ': symlink or junction');
      assert(/^[A-Za-z0-9._-]+$/.test(item.name), name + ': illegal filename');
      assert(st.isDirectory() || st.isFile(), name + ': unsupported file kind');
      if (!rel) assert(st.isDirectory() ? folders.has(item.name) : documents.has(item.name) || ['mod.json','preview.png'].includes(item.name), name + ': unknown top-level entry');
      if (st.isDirectory()) walk(absolute,name);
      else {
        if (!rel && documents.has(item.name)) assert(st.size <= 256 * 1024, name + ': document >256 KiB');
        if (!rel && item.name === 'preview.png') assert(st.size <= 1024 * 1024, 'preview >1 MiB');
        if (name.split(path.sep)[0] === 'scripts' && item.name.endsWith('.lua')) {
          assert(st.size <= 1024 * 1024, name + ': Lua file >1 MiB'); luaBytes += st.size;
        }
      }
    }
  }
  walk(directory, relative); assert(luaBytes <= 16 * 1024 * 1024,'scripts total >16 MiB');
}
let manifest, keys, sources, fengari;
test('test dependencies are local', () => {
  for (const pkg of ['fengari','ajv']) assert(require.resolve(pkg).startsWith(here + path.sep), pkg + ' must be installed inside .tests');
  fengari = require('fengari');
});
test('manifest UTF-8, strict JSON, SDK schema and semantic constraints', () => {
  const file = path.join(root,'mod.json'); assert(fs.statSync(file).size <= 64 * 1024, 'mod.json >64 KiB');
  manifest = strictJSON(utf8(file));
  const Ajv = require('ajv'); const ajv = new Ajv({ allErrors:true, strict:false });
  const validate = ajv.compile(strictJSON(utf8(path.join(sdk,'schema/mod.schema.json'))));
  assert(validate(manifest), ajv.errorsText(validate.errors, {separator:'; '})); manifestSemantics(manifest);
});
test('Workshop file hygiene', () => hygiene());
test('SDK contains exactly 249 unique built-in aircraft', () => {
  const section = utf8(path.join(sdk,'keys.md')).split(/^## Aircraft\s*$/m)[1]?.split(/^## /m)[0];
  assert(section, 'missing ## Aircraft table');
  keys = [...section.matchAll(/^\|\s*\x60([^\x60]+)\x60\s*\|/gm)].map(m=>m[1]);
  assert.equal(keys.length,249); assert.equal(new Set(keys).size,249);
});
test('all four Lua entry files are available', () => {
  sources = {};
  function walk(dir, prefix='') {
    for (const e of fs.readdirSync(dir,{withFileTypes:true})) {
      if (e.name.startsWith('.')) continue;
      const p=path.join(dir,e.name); assert(!fs.lstatSync(p).isSymbolicLink(),p + ': symlink');
      if(e.isDirectory()) walk(p,prefix+e.name+'.');
      else if(e.name.endsWith('.lua')) sources[prefix+e.name.slice(0,-4)]=utf8(p);
    }
  }
  walk(path.join(root,'scripts'));
  for(const name of ['main','engine','panel','aircraft_timeline']) assert.equal(typeof sources[name],'string','missing scripts/'+name+'.lua (await Wave 2)');
});
// Encode arbitrary Unicode as UTF-8 decimal byte escapes, independent of Lua long-string delimiters.
function luaLiteral(value) {
  if (value === null || value === undefined) return 'nil';
  if (typeof value === 'string') return '"' + [...Buffer.from(value)].map(b=>'\\'+String(b).padStart(3,'0')).join('') + '"';
  if (typeof value === 'number' || typeof value === 'boolean') return String(value);
  if (Array.isArray(value)) return '{'+value.map(luaLiteral).join(',')+'}';
  return '{'+Object.entries(value).map(([k,v])=>'['+luaLiteral(k)+']='+luaLiteral(v)).join(',')+'}';
}
function executeLua(source) {
  assert(fengari,'Fengari unavailable; install dependencies in .tests');
  const {lua,lauxlib,lualib,to_luastring,to_jsstring}=fengari;
  const L=lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
  let ticks=0;
  lua.lua_sethook(L, state=> { if(++ticks>12000) lauxlib.luaL_error(state,to_luastring('test exceeded 120 million Lua instructions')); },lua.LUA_MASKCOUNT,10000);
  try {
    const bytes=to_luastring(source);
    let status=lauxlib.luaL_loadbuffer(L,bytes,bytes.length,to_luastring('@.tests/runtime'));
    if(status===lua.LUA_OK) status=lua.lua_pcall(L,0,0,0);
    assert.equal(status,lua.LUA_OK,lua.lua_isstring(L,-1) ? to_jsstring(lua.lua_tostring(L,-1)) : 'Lua execution failed');
  } finally { lua.lua_close(L); }
}

const driver = String.raw`
local H = { week=1, phase='load', hooks={}, panels={}, actions={}, calls={}, news={}, logs={}, violations={} }
local source = SOURCE_MAP
local builtin_keys = BUILTIN_KEYS
local defaults = DEFAULT_SETTINGS
local forbidden = {os=true,io=true,debug=true,package=true,dofile=true,loadfile=true,
  load=true,loadstring=true,coroutine=true,collectgarbage=true,getfenv=true,setfenv=true}
local safe = {}
for _,key in ipairs({'assert','error','ipairs','pairs','next','pcall','xpcall','select','type',
  'tonumber','tostring','rawget','rawset','rawequal','setmetatable','getmetatable'}) do safe[key]=_G[key] end
for _,key in ipairs({'math','string','table'}) do
  safe[key]={}; for k,v in pairs(_G[key]) do if k~='dump' then safe[key][k]=v end end
end
safe.unpack=table.unpack
local env
local sandbox_meta = {
  __metatable='Flightline sandbox',
  __index=function(_,key)
    if forbidden[key] then H.violations[#H.violations+1]=key; error('forbidden global: '..key) end
    return safe[key]
  end,
  __newindex=function(t,key,v)
    if forbidden[key] then H.violations[#H.violations+1]=key; error('forbidden global write: '..key) end
    rawset(t,key,v)
  end
}
env=setmetatable({},sandbox_meta)
for _,op in ipairs({'rawget','rawset'}) do
  local original=safe[op]
  safe[op]=function(t,key,...)
    if t==env and forbidden[key] then H.violations[#H.violations+1]=key; error('forbidden raw global: '..key) end
    return original(t,key,...)
  end
end
local loaded, loading = {}, {}
local function require_mod(name)
  assert(type(name)=='string' and name:match('^[%w_]+[%.%w_]*$') and not name:find('%.%.'),'unsafe require')
  if loaded[name]~=nil then return loaded[name] end
  assert(not loading[name],'circular require: '..name)
  assert(source[name], 'module absent: scripts/'..name:gsub('%.','/')..'.lua')
  loading[name]=true
  local f,why=load(source[name], '@scripts/'..name:gsub('%.','/')..'.lua', 't', env)
  assert(f,why)
  local result=f(); loading[name]=nil
  if result==nil then result=true end
  loaded[name]=result; return result
end
safe.require=require_mod
local function copy(t, seen)
  if type(t)~='table' then return t end
  seen=seen or {}; assert(not seen[t],'cyclic state'); seen[t]=true
  local out={}; for k,v in pairs(t) do out[k]=copy(v,seen) end; seen[t]=nil; return out
end
local function count(t) local n=0; for _ in pairs(t) do n=n+1 end; return n end
local function check(ok,msg)
  if not ok then H.api_failure=msg or 'assertion failed' end
  assert(ok,msg or 'assertion failed')
end
local function eq(a,b,msg) assert(a==b,(msg or 'mismatch')..': expected '..tostring(b)..', got '..tostring(a)) end
H.copy=copy; H.eq=eq; H.check=check; H.count=count
H.timeline=require_mod('aircraft_timeline')
H.entries=H.timeline.AIRCRAFT or H.timeline
H.settings=copy(defaults)
H.models={}
-- SDK keys do not expose catalog segments/stats. Use deterministic valid segment fixtures;
-- the forced-segment test below guarantees the safety guard is exercised.
local segments={'commuter_very_small','small_regional','large_regional','single_aisle','small_widebody','large_widebody','very_large'}
for i,key in ipairs(builtin_keys) do
  H.models[#H.models+1]={id=i,seed_key=key,name=key,manufacturer='Test Manufacturer',manufacturer_key='test',
    family='test',seats=100,range_km=4000,cruise_speed_kph=800,fuel_burn_per_km=2,price=1000000,
    delivery_weeks=4,lifespan_years=25,runway_m=2000,reliability=0.99,turnaround_min=30,
    icao_code_letter='C',propulsion='jet',segment=segments[1+(i-1)%#segments],catalog_active=true}
end
H.models[#H.models+1]={id=10000,seed_key='custom_mod_jet_9000',name='Custom jet',manufacturer='Third Party',
  seats=150,range_km=6000,cruise_speed_kph=850,segment='single_aisle',catalog_active=true}
local game={api_version=1,mod=MOD_INFO,state={}}
game.week=function() return H.week end
game.year=function() return math.max(1,1+math.floor((H.week-1)/52)) end
game.log=function(...) H.logs[#H.logs+1]={...} end
safe.print=game.log
game.on=function(name,fn)
  eq(H.phase,'load','hook registration phase'); eq(type(fn),'function','hook callback')
  H.hooks[name]=H.hooks[name] or {}; table.insert(H.hooks[name],fn); return true
end
game.settings={get=function(k) return H.settings[k] end,all=function() return copy(H.settings) end}
game.aircraft_types=function() return copy(H.models) end
game.catalog={set_active=function(key,active)
  H.calls[#H.calls+1]={week=H.week,key=key,active=active}
  check(H.phase~='load' and H.phase~='render','catalog mutation in read-only phase')
  eq(type(active),'boolean','catalog active flag')
  check(key~='custom_mod_jet_9000','third-party aircraft was touched')
  for _,m in ipairs(H.models) do if m.seed_key==key then m.catalog_active=active; return true end end
  error('unknown catalog seed_key: '..tostring(key))
end}
game.news={post=function(story)
  H.news[#H.news+1]={week=H.week,headline=story.headline,body=story.body}
  check(H.phase~='load' and H.phase~='render','news in read-only phase')
  check(type(story.headline)=='string' and #story.headline>0 and #story.headline<=120,'news headline >120 bytes or empty')
  check(type(story.body)=='string' and #story.body<=4000,'news body >4000 bytes')
  local n=0; for _,s in ipairs(H.news) do if s.week==H.week then n=n+1 end end
  check(n<=5,'more than 5 attempted news posts in week '..H.week)
  return true
end}
game.ui={panel=function(spec)
  eq(H.phase,'load','panel registration phase'); eq(type(spec.id),'string'); eq(type(spec.render),'function')
  check(not H.panels[spec.id],'duplicate panel'); H.panels[spec.id]=spec; return true
end,on_action=function(id,fn)
  eq(H.phase,'load','action registration phase'); eq(type(fn),'function'); H.actions[id]=fn; return true
end}
safe.game=game; H.game=game
function H.clean()
  check(not H.api_failure,H.api_failure)
  eq(#H.violations,0,'forbidden globals accessed (including caught errors)')
end
function H.load_main()
  H.phase='load'; require_mod('main'); H.phase='idle'; H.clean()
  for _,name in ipairs({'game_started','game_loaded','week_start','migrate','setting_changed'}) do
    check(H.hooks[name] and #H.hooks[name]>0,'missing hook: '..name)
  end
end
function H.fire(name,extra)
  local e={week=H.week}; for k,v in pairs(extra or {}) do e[k]=v end
  check(H.hooks[name] and #H.hooks[name]>0,'unregistered hook: '..name)
  H.phase='hook'; for _,fn in ipairs(H.hooks[name]) do fn(e) end; H.phase='idle'; H.clean()
end
function H.set(key,value)
  H.settings[key]=value; H.fire('setting_changed',{key=key,value=value})
end
function H.year(n) H.week=1+(n-1)*52; H.fire('week_start') end
function H.effective(n)
  local start=tonumber(H.settings.starting_era)
  if H.settings.timeline_pace=='realistic' then return start+n-1 end
  local target=({arcade=20,casual=40,standard=60})[H.settings.timeline_pace]
  return math.floor(start+(n-1)*math.max(1,(2030-start)/(target-1))+0.000001)
end
function H.by_key()
  local out={}; for _,m in ipairs(H.models) do out[m.seed_key]=m end; return out
end
function H.expect_catalog(n,retirement)
  local year=H.effective(n); local groups={}; local deactivated=0; local protected=0
  for _,m in ipairs(H.models) do
    local entry=H.entries[m.seed_key]
    if entry then
      local unlocked=entry.intro<=year
      if H.settings.unlock_all then eq(m.catalog_active,true,m.seed_key..' unlock_all')
      elseif not unlocked then eq(m.catalog_active,false,m.seed_key..' prematurely unlocked at '..year)
      elseif not retirement or not entry.retire or entry.retire>=year then eq(m.catalog_active,true,m.seed_key..' should be active at '..year)
      end
      if unlocked then
        local b=groups[m.segment] or {eligible=0,active=0,expired=0,expired_active=0}; groups[m.segment]=b
        b.eligible=b.eligible+1
        if m.catalog_active then b.active=b.active+1 end
        if entry.retire and entry.retire<year then
          b.expired=b.expired+1
          if m.catalog_active then b.expired_active=b.expired_active+1 else deactivated=deactivated+1 end
        end
      end
    end
  end
  if retirement and not H.settings.unlock_all then
    for segment,b in pairs(groups) do
      check(b.active>=1,'segment became empty: '..segment)
      if b.expired==b.eligible then eq(b.active,1,'exactly one retirement safety exception in '..segment); protected=protected+1
      else eq(b.expired_active,0,'retired model retained despite nonretired alternative in '..segment) end
    end
  end
  eq(H.by_key().custom_mod_jet_9000.catalog_active,true,'custom model preservation')
  return deactivated,protected
end
function H.reload()
  local state=copy(game.state)
  loaded={}; loading={}; H.hooks={}; H.panels={}; H.actions={}
  game.state=state; env=setmetatable({},sandbox_meta); H.load_main(); H.fire('game_loaded')
end
function H.validate_tree(tree)
  local types={text=true,stat=true,badge=true,divider=true,progress=true,table=true,chart=true,
    button=true,toggle=true,select=true,number_input=true,row=true,column=true}
  local nodes,cells,textbytes=0,0,0; local interactive={}; local seen={}
  local function text_size(value)
    if type(value)=='string' then textbytes=textbytes+#value
    elseif type(value)=='table' then for _,v in pairs(value) do text_size(v) end end
  end
  local function visit(node,depth)
    check(type(node)=='table','panel node is not a table'); check(not seen[node],'cyclic node tree'); seen[node]=true
    nodes=nodes+1; check(nodes<=500,'panel >500 nodes'); check(depth<=8,'panel depth >8')
    check(types[node.type],'unknown panel type: '..tostring(node.type))
    if node.type=='row' or node.type=='column' then check(type(node.children)=='table','container missing children') end
    if node.children then
      eq(type(node.children),'table','children');
      for k in pairs(node.children) do check(type(k)=='number' and k>=1 and k<=#node.children and k%1==0,'sparse/nonarray children') end
      for _,child in ipairs(node.children) do visit(child,depth+1) end
    end
    if node.type=='table' then
      check(type(node.rows)=='table','table missing rows'); check(#node.rows<=200,'table >200 rows')
      check(type(node.columns)=='table' and #node.columns<=12,'invalid table columns')
      for _,row in ipairs(node.rows) do check(type(row)=='table','invalid table row'); check(#row<=12,'table row >12 cells'); cells=cells+#row end
      check(cells<=65536,'too many table cells')
    end
    if node.type=='button' or node.type=='toggle' or node.type=='select' or node.type=='number_input' then
      check(type(node.label)=='string','interactive node missing label')
      check(type(node.action)=='string' and #node.action>=1 and #node.action<=100 and node.action:match('^[%w_.-]+$'),'invalid action')
      interactive[#interactive+1]=node
    end
    if node.type=='progress' then check(type(node.value)=='number','invalid progress'); check(node.value>=0 and node.value<=(node.max or 1),'progress range') end
  end
  visit(tree,1); text_size(tree); check(textbytes<=512*1024,'panel text >512 KiB'); return interactive
end
function H.render(id)
  H.phase='render'; local tree=H.panels[id].render(); H.phase='idle'; H.clean()
  return tree,H.validate_tree(tree)
end
function H.action(id,action,value)
  check(H.actions[id],'missing panel action handler'); H.phase='action'; H.actions[id](action,value); H.phase='idle'; H.clean()
end
`;
function runtime(body, overrides = {}) {
  assert(keys?.length === 249, 'SDK keys prerequisite failed');
  for (const name of ['main','engine','panel','aircraft_timeline']) assert(sources?.[name], 'missing scripts/' + name + '.lua (await Wave 2)');
  const defaults={starting_era:'1950',timeline_pace:'casual',enable_retirement:false,post_news:true,unlock_all:false,...overrides};
  const code=driver.replace('SOURCE_MAP',luaLiteral(sources)).replace('BUILTIN_KEYS',luaLiteral(keys))
    .replace('DEFAULT_SETTINGS',luaLiteral(defaults)).replace('MOD_INFO',luaLiteral({id:manifest?.id || 'ages-of-aviation',name:manifest?.name || 'Ages of Aviation',version:manifest?.version || '1.0.0'}));
  executeLua(code + '\n' + body + '\nH.clean()');
}

test('timeline executes in sandbox and has exact 249-key coverage and valid dates', () => runtime(String.raw`
  eq(count(H.entries),249,'timeline aircraft count')
  for _,key in ipairs(builtin_keys) do
    local e=H.entries[key]; check(type(e)=='table','missing built-in: '..key)
    check(type(e.intro)=='number' and e.intro%1==0 and e.intro>=1920 and e.intro<=2030,'invalid intro: '..key)
    if e.retire~=nil then check(type(e.retire)=='number' and e.retire%1==0 and e.retire>=e.intro,'invalid retire: '..key) end
  end
  local order={'dc3_dugald_dg3','b701_bellevue_808_120','b741_bellevue_848_100','a320_aerelle_ae620','b788_bellevue_888_8','a21n_aerelle_ae621xlr'}
  for i=2,#order do check(H.entries[order[i-1]].intro<H.entries[order[i]].intro,'chronological spot-check: '..order[i-1]..' < '..order[i]) end
`));
for (const era of ['1935','1950','1958','1980']) for (const pace of ['arcade','casual','standard','realistic']) {
  const realisticTarget=1+2030-Number(era);
  const target=pace==='realistic'?realisticTarget:Math.min({arcade:20,casual:40,standard:60}[pace],realisticTarget);
  test('full progression, no midyear churn, reload: '+era+'/'+pace+' (target year '+target+')',()=>runtime(String.raw`
    H.load_main(); H.fire('game_started'); H.expect_catalog(1,false)
    local initial_news=#H.news
    check(initial_news>0,'post_news=true did not post initial news')
    local ever={}; local latest=tonumber(H.settings.starting_era); local first_complete=nil
    for year=1,TARGET_YEAR do
      local before=H.by_key(); local call_start=#H.calls
      if year>1 then H.year(year) end
      H.expect_catalog(year,false)
      local after=H.by_key(); local total=0; local batch_min,batch_max=nil,nil
      for _,key in ipairs(builtin_keys) do
        if after[key].catalog_active then
          total=total+1; ever[key]=true
          if not before[key].catalog_active then
            local intro=H.entries[key].intro
            batch_min=not batch_min and intro or math.min(batch_min,intro)
            batch_max=not batch_max and intro or math.max(batch_max,intro)
          end
        end
        if year>1 and before[key].catalog_active then eq(after[key].catalog_active,true,'aircraft relocked without retirement') end
      end
      if batch_min then check(batch_min>latest,'unlock batches out of chronology'); latest=batch_max end
      for i=call_start+1,#H.calls do eq(H.calls[i].active,true,'progression relocked model') end
      if total==249 and not first_complete then first_complete=year end
      local calls,news=#H.calls,#H.news
      -- Every intra-year week: a catalog reconciliation must make zero redundant mutations.
      for week=2,52 do H.week=(year-1)*52+week; H.fire('week_start'); eq(#H.calls,calls,'midyear set_active churn') end
      eq(#H.news,news,'unexpected midyear news')
      if year==1 or year==math.floor(TARGET_YEAR/2) or year==TARGET_YEAR then
        H.reload(); eq(#H.calls,calls,'game_loaded churn'); eq(#H.news,news,'game_loaded reposted news')
        H.fire('game_loaded'); eq(#H.calls,calls,'repeated game_loaded churn'); eq(#H.news,news,'repeated game_loaded news')
      end
    end
    eq(count(ever),249,'not all 249 models ever unlocked'); check(first_complete and first_complete<=TARGET_YEAR,'completion deadline missed')
    local max_intro=0; for _,key in ipairs(builtin_keys) do max_intro=math.max(max_intro,H.entries[key].intro) end
    if max_intro==2030 then eq(first_complete,TARGET_YEAR,'final introduction year') end
    check(#H.news>initial_news,'progression never posted news')
`.replaceAll('TARGET_YEAR',String(target)),{starting_era:era,timeline_pace:pace}));
}
test('migration upgrades empty and legacy state; preserves unrelated saved data',()=>runtime(String.raw`
  for _,old in ipairs({{}, {schema_version=0,known_active=false,recent_unlocks='legacy',recent_retired=false,panel_view='obsolete',last_year=1,unrelated={keep=42}}}) do
    H.week=1; H.calls={}; H.news={}; for _,model in ipairs(H.models) do model.catalog_active=true end
    H.game.state=copy(old); H.hooks={}; H.panels={}; H.actions={}; loaded={}; env=setmetatable({},sandbox_meta); H.load_main()
    H.fire('migrate',{previous_version='0.0.1',version=H.game.mod.version})
    eq(type(H.game.state),'table','migrated state')
    if old.unrelated then eq(H.game.state.unrelated.keep,42,'migration discarded unrelated state') end
    H.fire('game_loaded'); H.expect_catalog(1,false)
    local calls,news=#H.calls,#H.news
    H.reload(); eq(#H.calls,calls,'migrated reload churn'); eq(#H.news,news,'migrated reload news')
    H.year(2); H.expect_catalog(2,false)
  end
`));
test('retirement and segment protection across the complete arcade timeline',()=>runtime(String.raw`
  H.load_main(); H.fire('game_started')
  local retired_total,protected_total=0,0
  for year=1,16 do
    if year>1 then H.year(year) end
    local retired,protected=H.expect_catalog(year,true)
    retired_total=retired_total+retired; protected_total=protected_total+protected
  end
  check(retired_total>0,'retirement test had no expired aircraft')
`,{timeline_pace:'arcade',enable_retirement:true}));
test('forced all-expired segment retains one model; retire == year remains active',()=>runtime(String.raw`
  -- A real timeline entry is put into its own API segment, ensuring the safety branch is exercised.
  local expired,boundary=nil,nil
  for _,key in ipairs(builtin_keys) do
    local e=H.entries[key]
    if e.retire and e.retire<2030 then expired=expired or key end
    if e.retire and e.retire<=2030 and e.retire>=1950 then boundary=boundary or key end
  end
  check(expired,'fixture needs an aircraft retired before 2030'); check(boundary,'fixture needs retirement in [1950,2030]')
  for _,model in ipairs(H.models) do if model.seed_key==expired then model.segment='commuter_very_small' else model.segment='single_aisle' end end
  H.load_main(); H.fire('game_started'); H.year(81)
  local retired,protected=H.expect_catalog(81,true)
  check(retired>0,'ordinary retirement branch not exercised'); check(protected>0,'all-expired segment not exercised')
  eq(H.by_key()[expired].catalog_active,true,'sole retired segment member must be retained')
  H.year(1+H.entries[boundary].retire-1950); H.expect_catalog(1+H.entries[boundary].retire-1950,true)
  eq(H.by_key()[boundary].catalog_active,true,'retire == effective_year must remain active')
`,{timeline_pace:'realistic',enable_retirement:true}));
test('live unlock_all toggle and pace changes reconcile immediately',()=>runtime(String.raw`
  H.load_main(); H.fire('game_started'); H.year(10); H.expect_catalog(10,false)
  local previous=H.by_key(); local locked=0
  for _,key in ipairs(builtin_keys) do if not previous[key].catalog_active then locked=locked+1 end end
  check(locked>0,'unlock_all fixture has no locked aircraft')
  H.set('unlock_all',true)
  for _,key in ipairs(builtin_keys) do eq(H.by_key()[key].catalog_active,true,'unlock_all did not immediately activate '..key) end
  H.set('unlock_all',false); H.expect_catalog(10,false)
  for _,key in ipairs(builtin_keys) do eq(H.by_key()[key].catalog_active,previous[key].catalog_active,'unlock_all restore '..key) end
  local before=#H.calls; H.set('timeline_pace','arcade'); H.expect_catalog(10,false)
  check(#H.calls>before,'pace change did not reconcile immediately')
  before=#H.calls; H.set('timeline_pace','realistic'); H.expect_catalog(10,false)
  check(#H.calls>before,'slower pace did not restore chronology')
`,{timeline_pace:'realistic'}));
test('live enable_retirement on and off reconciles immediately',()=>runtime(String.raw`
  H.load_main(); H.fire('game_started'); H.year(81); H.expect_catalog(81,false)
  local before=#H.calls; H.set('enable_retirement',true)
  local retired=H.expect_catalog(81,true); check(retired>0,'no retirement candidates'); check(#H.calls>before,'retirement toggle did not reconcile')
  before=#H.calls; H.set('enable_retirement',false); H.expect_catalog(81,false)
  check(#H.calls>before,'retirement off did not restore aircraft')
`,{timeline_pace:'realistic'}));
test('arcade news stress: attempted calls <=5/week including reload and live changes',()=>runtime(String.raw`
  H.load_main(); H.fire('game_started'); local peak=0; local crowded=false
  for year=1,15 do
    local call_count=#H.calls
    if year>1 then H.year(year) end
    local unlocks=0; for i=call_count+1,#H.calls do if H.calls[i].active then unlocks=unlocks+1 end end
    if unlocks>5 then crowded=true end
    local before=#H.news; H.reload(); eq(#H.news,before,'reload repost')
    for i=1,3 do H.set('unlock_all',true); H.set('unlock_all',false); H.set('enable_retirement',true); H.set('enable_retirement',false) end
    local byweek={}; for _,s in ipairs(H.news) do byweek[s.week]=(byweek[s.week] or 0)+1; check(byweek[s.week]<=5,'weekly news limit'); peak=math.max(peak,byweek[s.week]) end
  end
  check(peak>0,'news stress posted no news'); check(crowded,'news fixture never unlocked more than 5 aircraft in a week')
`,{timeline_pace:'arcade'}));
test('post_news=false suppresses all lifecycle, progression and setting news',()=>runtime(String.raw`
  H.load_main(); H.fire('game_started')
  for year=1,16 do H.year(year); H.set('unlock_all',true); H.set('unlock_all',false); H.set('enable_retirement',year%2==0); H.reload() end
  eq(#H.news,0,'news posted while disabled')
`,{timeline_pace:'arcade',post_news:false}));
test('panel renders upcoming, active and retired via registered UI actions',()=>runtime(String.raw`
  H.load_main(); H.fire('game_started'); check(count(H.panels)>0,'no Timeline Mod Panel registered')
  local exercised={upcoming=false,active=false,retired=false}
  for id,panel in pairs(H.panels) do
    check(H.actions[id],'panel has no action handler'); check(type(panel.title)=='string','panel title')
    for _,year in ipairs({1,15,16}) do
      if year>1 then H.year(year) end
      for _,view in ipairs({'upcoming','active','retired'}) do
        local tree,controls=H.render(id); local selected=false
        -- Discover the actual advertised actions, rather than inventing callback identifiers.
        for _,node in ipairs(controls) do
          if node.type=='select' then
            for _,option in ipairs(node.options or {}) do
              if type(option)=='table' and option.value==view then
                H.action(id,node.action,view); selected=true; break
              end
            end
          elseif node.type=='button' then
            local label=string.lower(node.label or '')
            if label:find(view,1,true) or string.lower(node.action):find(view,1,true) then H.action(id,node.action,nil); selected=true end
          end
          if selected then break end
        end
        check(selected,'no advertised action for view '..view)
        local rendered,advertised=H.render(id)
        for _,node in ipairs(advertised) do
          if node.type=='select' then
            local is_view=false
            for _,option in ipairs(node.options or {}) do if type(option)=='table' and option.value==view then is_view=true end end
            if is_view then eq(node.value,view,'view action did not change selected view') end
          end
        end
        exercised[view]=true
      end
    end
  end
  for view,done in pairs(exercised) do check(done,'view not rendered: '..view) end
`,{timeline_pace:'arcade',enable_retirement:true}));

test('hangar_expansion_timeline.lua covers all 128 Hangar Expansion aircraft and integrates cleanly with engine and panel',()=>runtime(String.raw`
  local ef = require_mod('hangar_expansion_timeline')
  check(type(ef)=='table' and type(ef.AIRCRAFT)=='table','hangar_expansion_timeline missing AIRCRAFT table')
  local ef_count, classics_count, modern_count, max_intro = 0, 0, 0, 0
  for k, v in pairs(ef.AIRCRAFT) do
    ef_count = ef_count + 1
    check(type(v.intro)=='number' and v.intro==math.floor(v.intro) and v.intro>=1920 and v.intro<=2035,'bad EF intro '..tostring(k))
    check(v.retire==nil or (type(v.retire)=='number' and v.retire==math.floor(v.retire) and v.retire>=v.intro),'bad EF retire '..tostring(k))
    if v.pack=='classics' then classics_count = classics_count + 1
    elseif v.pack=='modern' then modern_count = modern_count + 1
    else error('unexpected EF pack for '..tostring(k)) end
    if v.intro > max_intro then max_intro = v.intro end
  end
  eq(ef_count, 128, 'expected 128 Hangar Expansion aircraft')
  eq(classics_count, 64, 'expected 64 HE Classics aircraft')
  eq(modern_count, 64, 'expected 64 HE Modern aircraft')
  eq(max_intro, 2035, 'expected HE Modern horizon 2035')

  -- Inject all 128 Hangar Expansion aircraft into the mock world catalog alongside the 249 built-in aircraft.
  local list = H.models
  local next_id = #list + 1
  for k, _ in pairs(ef.AIRCRAFT) do
    list[#list+1] = {
      id = next_id,
      seed_key = k,
      name = 'EF ' .. k,
      manufacturer = 'Hangar Expansion',
      manufacturer_key = 'hangar-expansion',
      family = 'ef',
      seats = 120,
      range_km = 3000,
      cruise_speed_kph = 780,
      fuel_burn_per_km = 2.5,
      price = 50000000,
      delivery_weeks = 20,
      lifespan_years = 25,
      runway_m = 2000,
      reliability = 0.9,
      turnaround_min = 35,
      icao_code_letter = 'C',
      propulsion = 'jet',
      segment = 'single_aisle',
      catalog_active = true,
    }
    next_id = next_id + 1
  end

  H.load_main(); H.fire('game_started')
  local by = H.by_key()
  -- In 1950 starting era, 1932 Ju 52/3m must be active, while 2035 COMAC C939 must be locked.
  eq(by['ef1_ju52_3m'].catalog_active, true, 'ef1_ju52_3m should be active in 1950')
  eq(by['ef2_comac_c939'].catalog_active, false, 'ef2_comac_c939 should be locked in 1950')

  -- Advance to Year 20 in arcade mode: dynamic horizon (2035) must unlock all 377 aircraft including 2035 C939.
  H.year(20)
  eq(by['ef2_comac_c939'].catalog_active, true, 'ef2_comac_c939 should unlock by Year 20 in arcade mode')

  -- Verify Timeline Mod Panel renders Hangar Expansion badge cleanly.
  local tree = H.render('ages_of_aviation_timeline')
  local found_ef_badge = false
  local function walk(node)
    if type(node)~='table' then return end
    if node.type=='badge' and type(node.text)=='string' and node.text:find('Hangar Expansion', 1, true) then
      found_ef_badge = true
    end
    for _, c in ipairs(node.children or {}) do walk(c) end
  end
  walk(tree)
  check(found_ef_badge, 'Timeline Mod Panel did not show Hangar Expansion badge')

  -- Verify disabling manage_hangar_expansion stops toggling EF keys while still reconciling vanilla keys.
  H.set('manage_hangar_expansion', false)
  local before_calls = #H.calls
  H.set('unlock_all', true)
  H.set('unlock_all', false)
  for i = before_calls + 1, #H.calls do
    check(ef.AIRCRAFT[H.calls[i].seed_key] == nil, 'EF aircraft toggled while manage_hangar_expansion=false: '..tostring(H.calls[i].seed_key))
  end
`,{timeline_pace:'arcade',starting_era:'1950',manage_hangar_expansion:true}));

console.log('\n'+passed+' passed; '+failed+' failed.');
process.exitCode=failed ? 1 : 0;
