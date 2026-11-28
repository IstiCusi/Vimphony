"""Behavioral checks against the original personal configuration contract."""
import argparse, json, traceback, sys
from pathlib import Path
from support import Editor, ROOT
p=argparse.ArgumentParser()
for name in ('nvim','clangd','report'): p.add_argument('--'+name,required=True)
a=p.parse_args()
report={'passed':False,'steps':[],'overrides':[],'messages':[]}
e=None
def passed(text):
    report['steps'].append(text)
    print('PASS',text,flush=True)
try:
    e=Editor(a.nvim,a.clangd,report)
    report['nvim']=e.lua('return tostring(vim.version())')
    old=json.loads((ROOT/'tests/baseline/clective-settings.json').read_text())
    new=e.lua('return require("plugins.clective").opts')
    for key in ('default_profile','build_dirs','profiles'):
        assert new[key]==old[key],(key,new[key],old[key])
    effective=e.lua('return require("clective").options().profiles')
    for name,settings in old['profiles'].items():
        for key,value in settings.items():
            assert effective[name][key]==value,(name,key)
    passed('Every original Clective profile, SDK path, language and discovery/build setting is unchanged')
    assert e.lua('return vim.wait(7000,function() local c=vim.lsp.get_clients({bufnr=0,name="clangd"})[1];return c and c.initialized end)')
    for key,word in [(' Ko','lsp_document_symbols'),(' Kw','lsp_dynamic_workspace_symbols')]:
        assert word in e.map(key)['rhs']
        e.keys(key,500)
        assert e.n.current.buffer.options['filetype']=='TelescopePrompt'
        e.keys('<Esc><Esc>')
    passed('Original Space Ko/Kw open the document and dynamic workspace symbol pickers')
    e.n.api.buf_set_lines(0,0,-1,False,['first line','second line','third line'])
    e.n.funcs.setreg('+','CLIPBOARD SENTINEL')
    e.n.funcs.setreg('a','NAMED SENTINEL')
    e.n.api.win_set_cursor(0,[2,3])
    e.keys(' GG')
    assert e.n.current.buffer[:]==['']
    assert e.n.funcs.getreg('+')=='CLIPBOARD SENTINEL' and e.n.funcs.getreg('a')=='NAMED SENTINEL'
    e.keys('u')
    assert e.n.current.buffer[:]==['first line','second line','third line']
    passed('Space GG works away from the first line, preserves registers and can be undone')
    # Spy only on the formatter boundary; run the real WA command and writes.
    first=e.project/'save-one.txt'; second=e.project/'save-two.txt'
    e.edit(first,'one\n'); b1=e.n.current.buffer.number; e.n.current.line='ONE'
    e.edit(second,'two\n'); b2=e.n.current.buffer.number; e.n.current.line='TWO'
    # edit! discarded the first modification: recreate it without entering it.
    e.n.api.buf_set_lines(b1,0,-1,False,['ONE'])
    calls=e.lua('''local c=require('conform');local saved=c.format;local calls={}
      c.format=function(opts)calls[#calls+1]=(opts and opts.bufnr) or vim.api.nvim_get_current_buf() end
      local ok,err=pcall(vim.cmd.WA);c.format=saved;assert(ok,err);return calls''')
    assert calls==[b2],calls
    assert first.read_text()=='ONE\n' and second.read_text()=='TWO\n'
    report['overrides'].append('WA formatter boundary recorded; real buffer writes performed')
    passed('Original WA formats only the current buffer and writes all modified buffers')
    e.edit(e.project/'hover.py','value = 1\n')
    assert e.lua('return vim.fn.maparg("<leader>k","n",false,true).callback==vim.lsp.buf.hover')
    e.edit(e.project/'other.java','class Other {}\n')
    assert not e.map(' k') and not e.map(' Ko') and not e.map(' Kw')
    passed('Python Space k keeps LSP hover; Python/Clective keys do not leak into Java')
    assert e.lua('''for _,name in ipairs({'OilOpen','OilOpenSplit','ToggleHlsearch','ToggleCopilot','print_with_minted','SearchManPageForCurrentWord'})do assert(type(_G[name])=='function',name) end
      return require('rootmeta')==require('config.rootmeta')''')
    passed('Original callable Lua helpers and the rootmeta module entry point remain available')
    e.close();e=None
    assert not report.get('deprecations') and not report.get('editor_errors'),report
    assert not [m for m in report['messages'] if m['level']>=3],report['messages']
    report['passed']=True
except Exception:
    report['error']=traceback.format_exc()
    print(report['error'],flush=True)
finally:
    if e: e.close()
    report['overrides']=sorted(set(report['overrides']))
    Path(a.report).write_text(json.dumps(report,indent=2)+'\n')
sys.exit(not report['passed'])
