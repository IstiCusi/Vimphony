#!/usr/bin/env python3
"""Check external German notes, actual Docpair navigation and Lua preservation."""
import argparse,json,re,tempfile,zipfile
from pathlib import Path
import pynvim
p=argparse.ArgumentParser();p.add_argument('--nvim',required=True);p.add_argument('--report',required=True,type=Path)
a=p.parse_args();root=Path(__file__).resolve().parents[1]
inventory=json.loads((root/'doc/documentation-inventory.json').read_text())
report={'passed':False,'checks':[],'unchanged_lua':[]}
n=pynvim.attach('child',argv=[str(Path(a.nvim).resolve()),'--embed','--headless','-u','NONE','-i','NONE','-n'])
try:
    assert not (root/'docs').exists(), 'Documentation must have one root: doc/'
    assert (root/'doc/pdf/Neovim-Keybindings-Plugin-Cheatsheet-2026-11-22.pdf').read_bytes().startswith(b'%PDF-')
    helptext=(root/'doc/phonon.txt').read_text()
    assert helptext.count('External configuration explanations live in .documented/FILENAME_info beside')==1
    for file in root.rglob('*'):
        rel=file.relative_to(root)
        if not file.is_file() or set(rel.parts)&{'installations','.git','__pycache__','.documented'} or file.suffix in {'.zip','.pyc'}:continue
        assert rel.as_posix() in inventory,rel
    report['checks'].append('Single doc/ root, bundled PDF, deduplicated native help and complete file inventory')
    for source,entry in inventory.items():
        assert (root/source).is_file(),source
        note=root/entry['notes'];assert note.is_file() and len(note.read_text())>100,source
        for url in re.findall(r'\]\(([^)]+)\)',note.read_text()):
            if re.match(r'\w+://|#',url):continue
            assert (note.parent/url.split('#')[0]).resolve().exists(),(source,url)
    report['checks'].append(f'{len(inventory)} owned files have German sidecars with valid local links')
    changed={'init.lua','lua/config/lazy.lua','lua/keymaps.lua','lua/plugins/docpair.lua','lua/plugins/treesitter.lua',
      'lua/plugins/telescope.lua','lua/plugins/mason.lua','lua/phonon/health.lua',
      'lua/config/diagnostics.lua','lua/config/docpair.lua','lua/toggle_lsp_diagnostics.lua'}
    report['intentional_changes']=sorted(changed)
    with tempfile.TemporaryDirectory() as tmp,zipfile.ZipFile(root/'NICHT-AKTIV-Originale-und-Altstaende-2026-11-22.zip') as z:
        for file in [root/'init.lua',*sorted((root/'lua').rglob('*.lua'))]:
            rel=file.relative_to(root).as_posix();text=file.read_text()
            assert 'Deutsche Docpair-Erklärung' not in text,rel
            n.exec_lua('assert(loadfile(...))',str(file))
            if rel in changed:continue
            old=Path(tmp)/'baseline.lua';old.write_bytes(z.read('vorheriges-cleanup/nvim/'+rel))
            assert n.exec_lua('local a,b=...;return string.dump(assert(loadfile(a)),true)==string.dump(assert(loadfile(b)),true)',str(old),str(file)),rel
            report['unchanged_lua'].append(rel)
    report['checks'].append(f'{len(report["unchanged_lua"])} unchanged executable Lua files; documented changes explicitly separated')
    n.ui_attach(160,45,rgb=True)
    n.exec_lua('''local r=...;vim.opt.rtp:prepend(r);vim.opt.rtp:append(r..'/installations/plugins/docpair.nvim')
      vim.opt.rtp:append(r..'/installations/plugins/nvim-treesitter');vim.opt.rtp:prepend(r..'/installations/treesitter')
      vim.opt.hidden=true;vim.g.mapleader=' ';require('keymaps').apply(require('keymaps').docpair)
      require('docpair').setup(require('plugins.docpair').opts)''',str(root))
    samples=['init.lua','lua/keymaps.lua','lua/config/compat.lua','lua/plugins/treesitter.lua','lua/plugins/clective.lua','lazy-lock.json',
      'doc/guides/KEYS.md','doc/guides/VALIDATION.md','doc/documentation-inventory.json','tests/results/plugin-management.json','doc/phonon.txt']
    for rel in samples:
        n.api.cmd({'cmd':'edit','args':[str(root/rel)]},{})
        n.input('<Space>pp');n.exec_lua('vim.wait(150)')
        pair=n.exec_lua('return require("docpair").inspect()[1]')
        assert pair['view']=='notes',(rel,pair)
        assert Path(pair['notes'])==root/inventory[rel]['notes']
        assert inventory[rel]['purpose'] in '\n'.join(n.api.buf_get_lines(pair['notes_buffer'],0,-1,False)),rel
        n.command('DocumentedClose')
    report['checks'].append(f'Space pp opens matching Notes for {len(samples)} actual files, including moved guides, inventory and test reports')
    n.api.cmd({'cmd':'edit','args':[str(root/'lua/keymaps.lua')]},{})
    n.input('<Space>pp');n.exec_lua('vim.wait(120)')
    pair=n.exec_lua('return require("docpair").inspect()[1]')
    lines=n.api.buf_get_lines(pair['notes_buffer'],0,-1,False)
    match=next((i,len(line[:line.index('[Aktionen]')].encode())) for i,line in enumerate(lines) if '[Aktionen]' in line)
    n.api.set_current_win(pair['notes_window']);n.api.win_set_cursor(pair['notes_window'],[match[0]+1,match[1]])
    report['link_debug']=n.exec_lua('return {context=require("docpair.manager").context(),line=vim.api.nvim_get_current_line(),cursor=vim.api.nvim_win_get_cursor(0),url=require("docpair.links").at(vim.api.nvim_buf_get_lines(0,0,-1,false),vim.fn.line("."),vim.fn.col("."))}')
    assert n.exec_lua('return require("docpair").follow()')
    n.exec_lua('vim.wait(150)')
    pair=n.exec_lua('return require("docpair").inspect()[1]')
    assert Path(pair['source'])==root/'lua/config/actions.lua' and pair['view']=='notes',pair
    report['checks'].append('A relative link in the external keymap explanation follows the source and matching external documentation')
    report['nvim']=n.exec_lua('return tostring(vim.version())');report['passed']=True
finally:
    try:n.command('qa!')
    except EOFError:pass
    n.close();a.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
print('\n'.join('PASS '+x for x in report['checks']))
