#!/usr/bin/env python3
"""Exercise external Notes and the preserved diagnostic controls in the full setup."""
import argparse, json
from pathlib import Path
from support import Editor, ROOT

p=argparse.ArgumentParser()
p.add_argument('--nvim',required=True);p.add_argument('--clangd',required=True)
p.add_argument('--report',required=True,type=Path)
a=p.parse_args(); report={'passed':False,'checks':[],'messages':[],'overrides':[]}
e=Editor(a.nvim,a.clangd,report)
try:
    assert e.lua('return require("config.diagnostics")==require("toggle_lsp_diagnostics")')
    assert e.lua('return vim.diagnostic.config().virtual_text') is False
    e.lua('''ns=vim.api.nvim_create_namespace('preserved-test');vim.diagnostic.set(ns,0,{{lnum=1,col=0,message='Diagnostic retained',severity=vim.diagnostic.severity.WARN}})''')
    e.keys('<Space>nd')
    assert e.lua('return vim.diagnostic.config().virtual_text') is True
    assert e.lua('return vim.diagnostic.config().signs.text[vim.diagnostic.severity.ERROR]')==' '
    e.keys('<Space>nd')
    assert e.lua('return vim.diagnostic.config().virtual_text') is False
    assert e.lua('return #vim.diagnostic.get(0,{namespace=ns})')==1
    report['checks'].append('Space nd toggles display; original icons and stored diagnostic data survive')
    for command in ('ToggleDiagDefault','ToggleDiagOff','ToggleDiagOn','ToggleDiag'):
        e.cmd(command)
    for plug in ('underline','signs','vtext','update_in_insert','default','off','on'):
        e.lua('local k=...;local m=vim.fn.maparg(k,"n",false,true);assert(type(m.callback)=="function");m.callback()', '<Plug>(toggle-lsp-diag-'+plug+')')
    e.lua('vim.fn.maparg("<Plug>(toggle-lsp-diag)","n",false,true).callback()')
    e.lua('require("toggle_lsp_diagnostics").turn_on_default_diagnostics()')
    report['checks'].append('All four Ex commands, eight Plug targets and the historical Lua module work')
    e.keys('<Space>pp'); assert e.lua('return require("docpair").inspect()[1].view')=='text'
    e.cmd('DocumentedClose')
    report['checks'].append('Files without a sidecar keep the previous Text view')
    source=e.project/'settings.lua'; other=e.project/'other.lua'
    source.write_text('local answer = 42\nreturn answer\n');other.write_text('return "target"\n')
    notes=e.project/'.documented';notes.mkdir()
    first=notes/'settings.lua_info';first.write_text('# Eigene Erklärung\n\n[Ziel](../other.lua)\n')
    (notes/'other.lua_info').write_text('# Zielerklärung\n\nExtern gespeichert.\n')
    original=source.read_bytes();e.edit(source);e.keys('<Space>pp')
    pair=e.lua('return require("docpair").inspect()[1]')
    assert pair['view']=='notes' and Path(pair['notes'])==first
    e.n.api.set_current_win(pair['notes_window']);e.keys('gg')
    e.lua('vim.api.nvim_buf_set_lines(0,-1,-1,false,{"Zusatz in separater Notiz."})');e.cmd('write')
    assert source.read_bytes()==original and 'Zusatz' in first.read_text()
    e.n.api.win_set_cursor(pair['notes_window'],[3,0]);e.keys('gx')
    pair=e.lua('return require("docpair").inspect()[1]')
    assert Path(pair['source'])==other and pair['view']=='notes'
    assert 'Zielerklärung' in '\n'.join(e.n.api.buf_get_lines(pair['notes_buffer'],0,-1,False))
    e.keys('<Space>pb'); assert Path(e.lua('return require("docpair").inspect()[1].source'))==source
    e.keys('<Space>pf'); assert Path(e.lua('return require("docpair").inspect()[1].source'))==other
    report['checks'].append('Space pp opens external Notes; edits preserve source bytes; gx and back/forward follow paired notes')
    e.cmd('DocumentedClose')
    e.edit(ROOT/'lua/keymaps.lua');e.keys('<Space>pp')
    pair=e.lua('return require("docpair").inspect()[1]')
    assert pair['view']=='notes' and Path(pair['notes'])==ROOT/'lua/.documented/keymaps.lua_info'
    report['checks'].append('Real configuration keymaps.lua opens its existing German sidecar immediately')
    report['nvim']=e.lua('return tostring(vim.version())')
    # Preserve the parsed production sources for separate Git-management checks.
    report['sources']=e.lua('''local out={};for name,p in pairs(require('lazy.core.config').plugins) do
      out[name]={url=p.url,branch=p.branch,version=p.version,commit=p.commit,dir=p.dir,pin=p.pin}
      end;return out''')
    report['passed']=True
finally:
    e.close()
    report['passed']=report['passed'] and not report.get('editor_errors') and not report.get('deprecations') and not any(x.get('level',2)>=3 for x in report['messages'])
    a.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
assert report['passed'],report
print('\n'.join('PASS '+s for s in report['checks']))
