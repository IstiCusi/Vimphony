#!/usr/bin/env python3
"""Check the actual Which-Key popup, not just icon definitions in Lua tables."""
import argparse
import json
import traceback
from pathlib import Path
from support import Editor

p = argparse.ArgumentParser()
p.add_argument('--nvim', required=True)
p.add_argument('--clangd', required=True)
p.add_argument('--report', required=True, type=Path)
a = p.parse_args()
report = {'passed': False, 'steps': [], 'messages': [], 'overrides': []}
e = None

def step(text):
    report['steps'].append(text)
    print('PASS', text, flush=True)

def popup():
    return '\n'.join(e.lua('''
      local lines={}
      for _,w in ipairs(vim.api.nvim_list_wins()) do
        local b=vim.api.nvim_win_get_buf(w)
        if vim.bo[b].filetype=='wk' then
          vim.list_extend(lines,vim.api.nvim_buf_get_lines(b,0,-1,false))
        end
      end
      return lines
    '''))

def shown(icon, description):
    text = popup()
    assert any(icon in line and description in line for line in text.splitlines()), (icon, description, text)

try:
    e = Editor(a.nvim, a.clangd, report, 'java')
    report['nvim'] = e.lua('return tostring(vim.version())')
    e.keys(' ', 750)
    for icon, name in [('📖','Docpair'),('📂','Explorer'),('💾','Sessions'),('🌱','Git'),
                       ('🌀','Surround'),('⏻','Tools and toggles'),('🔳','Window'),
                       ('🗒️','Notes'),('⚠️','Diagnostics and lists')]:
        shown(icon, name)
    shown('🦘','Leap to target')
    shown('🛢️','Open directory in split')
    step('Original group and action icons appear in the actual Space popup')
    assert 'C/C++ profiles' not in popup() and 'KickAssembler' not in popup()
    assert not e.map(' Kc') and not e.map(' ka')
    step('Icon metadata does not expose Clective or KickAssembler in Java')
    e.keys('G', 750)
    shown('🗑️','Empty buffer')
    e.keys('<Esc>')
    e.keys('g', 750)
    shown('📏','Align text')
    e.keys('<Esc>')
    step('Original Space GG trash icon and ga ruler icon remain visible')

    cfile = e.project/'icons.c'
    e.edit(cfile, '/// Documentation\nint icons(void) { return 1; }\n')
    assert e.lua('return vim.wait(7000,function() local c=vim.lsp.get_clients({bufnr=0,name="clangd"})[1];return c and c.initialized end)')
    e.settle(250)
    e.keys(' ', 750)
    shown('🧰','C/C++ profiles')
    shown('🩹','Code')
    e.keys('r', 750)
    shown('✏️','Rename symbol')
    e.keys('<Esc>')
    e.keys(' c', 750)
    shown('🛠️','Code actions')
    e.keys('<Esc>')
    e.keys('g', 750)
    shown('🚀','Find implementations')
    shown('🔗','Find references')
    e.keys('<Esc>')
    step('LSP and C/C++ icons follow the active language and capabilities')

    e.keys(' pp')
    pair = e.lua('return require("docpair").inspect()[1]')
    e.n.api.set_current_win(pair['source_window'])
    e.keys(' ', 750)
    shown('📖','Docpair')
    e.keys('p', 750)
    e.keys('m')
    assert e.lua('return require("docpair").inspect()[1].view') == 'markdown'
    e.keys('<C-l>')
    assert e.n.current.window.handle == pair['notes_window']
    e.keys(' ', 750)
    shown('📖','Docpair')
    e.keys('<Esc>')
    e.keys('<C-h>')
    assert e.n.current.window.handle == pair['source_window']
    step('Icons coexist with delayed leader input and Ctrl-H/L in both Docpair panes')
    e.keys(' pq')
    e.edit(e.source)
    e.keys(' ', 750)
    shown('📖','Docpair')
    assert 'C/C++ profiles' not in popup() and not e.map(' Kc')
    e.keys('<Esc>')
    step('Returning to Java removes C/C++ entries while keeping general icons')
    e.edit(e.project/'hover.py', 'value = 1\n')
    e.keys(' ', 750)
    assert 'Show Python LSP hover' in popup(), popup()
    assert 'KickAssembler' not in popup(), popup()
    e.keys('<Esc>')
    step('Python Space k is shown as hover, without the KickAssembler group label')
    e.close();e=None
    assert not report.get('deprecations'), report.get('deprecations')
    assert not report.get('editor_errors'), report.get('editor_errors')
    assert not [m for m in report['messages'] if m.get('level',2)>=3],report['messages']
    report['passed']=True
except Exception:
    report['error']=traceback.format_exc()
finally:
    if e is not None:
        e.close()
    report['overrides']=sorted(set(report['overrides']))
    a.report.write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
if not report['passed']:
    print(report['error'])
    raise SystemExit(1)
