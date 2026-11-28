#!/usr/bin/env python3
"""Test the actual central keymap and plugin option tables with real Docpair/Oil.

This targeted integration test does not load all unrelated personal plugins.
"""
import argparse
import json
import tempfile
from pathlib import Path
import pynvim

p = argparse.ArgumentParser()
p.add_argument('--nvim', required=True)
p.add_argument('--docpair', type=Path, required=True)
p.add_argument('--oil', type=Path, required=True)
p.add_argument('--output', type=Path)
args = p.parse_args()
root = Path(__file__).resolve().parents[1]
checks = []
with tempfile.TemporaryDirectory(prefix='personal-docpair-') as tmp:
    a, b = Path(tmp)/'a.c', Path(tmp)/'b.c'
    a.write_text('/// [Other file](b.c#L5)\nint a;\n')
    b.write_text('/// First\nint b;\n\n/// Correct target\nint c;\n')
    n = pynvim.attach('child', argv=[str(Path(args.nvim).resolve()), '--embed', '--headless', '-u', 'NONE', '-i', 'NONE', '-n'])
    n.ui_attach(160, 40, rgb=True)
    try:
        n.exec_lua('''
          local config, docpair, oil = ...
          vim.opt.rtp:append(config); vim.opt.rtp:append(docpair); vim.opt.rtp:append(oil)
          vim.g.mapleader=' '; vim.opt.hidden=true; vim.opt.mouse='a'
          messages={}; vim.notify=function(m,l) table.insert(messages,{text=tostring(m),level=l or 2}) end
          local keys=require('keymaps')
          assert(#keys.audit()==0)
          keys.apply(keys.global); keys.apply(keys.docpair); keys.apply(keys.telescope)
          require('docpair').setup(require('plugins.docpair').opts)
          local oil_options=require('config.oil')
          oil_options.columns={} -- icons/devicons are irrelevant to navigation
          require('oil').setup(oil_options)
        ''', str(root), str(args.docpair.resolve()), str(args.oil.resolve()))
        def settle(): n.exec_lua('vim.wait(150);vim.cmd("redraw")')
        def keys(value): n.input(value); settle()
        def pair(): return n.exec_lua('return require("docpair").inspect()[1]')
        def focus(role): n.api.set_current_win(pair()[role+'_window']); settle()
        n.command('edit '+n.funcs.fnameescape(str(a))); keys('<Space>pp')
        assert pair()['source']==str(a)
        checks.append('Central Space pp opens the pair')
        keys('<Space>pm'); assert pair()['view']=='markdown'
        focus('notes'); keys('gg0gx')
        assert pair()['source']==str(b) and n.api.win_get_cursor(pair()['source_window'])[0]==5
        assert 'Correct target' in '\n'.join(n.api.buf_get_lines(pair()['doc_buffer'],0,-1,False))
        checks.append('Central gx follows relative link and selects target documentation')
        keys('<Space>pb'); assert pair()['source']==str(a)
        keys('<Space>pf'); assert pair()['source']==str(b)
        checks.append('Central Space pb/pf restore link history')
        focus('source'); keys('<Space>pm'); assert pair()['view']=='raw'
        assert n.exec_lua('return vim.fn.maparg("<Space>ff","n")') != ''
        assert n.exec_lua('return vim.fn.maparg("K","n",false,true).desc')=='Show context information'
        assert n.exec_lua('return vim.fn.maparg("<F1>","n",false,true).desc')=='Show configuration help'
        checks.append('Source leader keys and K/F1 definitions remain installed')
        n.exec_lua('require("oil").open_float(...)', tmp); settle()
        n.exec_lua('''
          for i=1,vim.api.nvim_buf_line_count(0) do
            local e=require('oil').get_entry_on_line(0,i)
            if e and e.name=='a.c' then vim.api.nvim_win_set_cursor(0,{i,0});break end
          end
        ''')
        keys('<Space>ep')
        assert pair()['source']==str(a) and pair()['view']=='raw'
        assert len(n.exec_lua('return require("docpair").inspect()'))==1
        checks.append('Central Oil Space ep reuses pair and view')
        # Exercise the source-side dispatcher without concealing the link.
        n.exec_lua('require("docpair").setup(vim.tbl_deep_extend("force",require("plugins.docpair").opts,{comments={hide=false}}))')
        focus('source'); n.current.window.cursor=(1,6); keys('gx')
        assert pair()['source']==str(b)
        checks.append('Central source gx also uses Docpair navigation')
        assert n.exec_lua('return messages')==[], n.exec_lua('return messages')
        checks.append('No notifications, warnings or errors during integration flow')
    finally:
        try: n.command('qa!')
        except (EOFError,OSError): pass
        n.close()
report={'checks': checks, 'passed':len(checks), 'failed':0}
print(json.dumps(report, indent=2))
if args.output: args.output.write_text(json.dumps(report,indent=2)+'\n')
