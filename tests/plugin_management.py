#!/usr/bin/env python3
"""Use real Lazy install/update/restore in a temporary Git-only integration sandbox."""
import argparse, json, os, subprocess, tempfile
from pathlib import Path
import pynvim
p=argparse.ArgumentParser();p.add_argument('--nvim',required=True);p.add_argument('--sources',required=True,type=Path);p.add_argument('--report',required=True,type=Path)
a=p.parse_args();root=Path(__file__).resolve().parents[1];lock=(root/'lazy-lock.json').read_text();sources=json.loads(a.sources.read_text())['sources']
report={'passed':False,'checks':[],'runtime_configurations_executed':False,'build_hooks_executed':False}
def git(path,*args):return subprocess.check_output(['git','-C',str(path),*args],text=True).strip()
with tempfile.TemporaryDirectory(prefix='phonon-lazy-clean-') as tmp:
    tmp=Path(tmp);lockfile=tmp/'lazy-lock.json';lockfile.write_text(lock)
    specs=[]
    for name,source in sources.items():
        if name=='lazy.nvim':continue
        assert source.get('url'),(name,source)
        s={k:source[k] for k in ('url','branch','version','commit') if source.get(k) is not None}
        s.update(name=name,lazy=True,build=False);specs.append(s)
    for kind in ('CONFIG','DATA','STATE','CACHE'):os.environ['XDG_'+kind+'_HOME']=str(tmp/kind.lower())
    os.environ.pop('NVIM_APPNAME',None)
    n=pynvim.attach('child',argv=[str(Path(a.nvim).resolve()),'--embed','--headless','-u','NONE','-i','NONE','-n'])
    try:
        n.exec_lua('''local path,root,lock,specs=...;vim.opt.rtp:prepend(path);vim.go.loadplugins=true
          require('lazy').setup({spec=specs,root=root,lockfile=lock,defaults={lazy=true},install={missing=false},
            checker={enabled=false},change_detection={enabled=false},concurrency=6,
            pkg={enabled=false},rocks={enabled=false},git={timeout=120}})''',str(root/'installations/plugins/lazy.nvim'),str(tmp/'plugins'),str(lockfile),specs)
        def phase(name,options):
            n.exec_lua('local method,opts=...;require("lazy.manage")[method](opts)',name,options)
            errors=n.exec_lua('''local out={};for name,p in pairs(require('lazy.core.config').plugins) do
              for _,t in ipairs(p._.tasks or {}) do if t:has_errors() then table.insert(out,{name=name,output=t.output}) end end
              end;return out''')
            assert not errors,errors
            report['checks'].append('Lazy '+name+' completed without failed tasks')
        phase('install',{'wait':True,'show':False,'lockfile':True})
        expected=json.loads(lock)
        for name in sources:
            if name=='lazy.nvim':continue
            path=tmp/'plugins'/name
            assert git(path,'rev-parse','HEAD')==expected[name]['commit'],name
            assert not git(path,'status','--porcelain','--untracked-files=no'),(name,git(path,'status','--porcelain'))
        report['checks'].append(f'{len(specs)} fresh remote clones match every locked commit and have unmodified tracked files')
        # The changed repositories must also survive an ordinary update.
        phase('update',{'wait':True,'show':False,'plugins':['docpair.nvim','nvim-zoxide','nvim-treesitter']})
        lockfile.write_text(lock)
        n.exec_lua('require("lazy.manage.lock").load()')
        phase('restore',{'wait':True,'show':False})
        revisions={}
        for name in sources:
            path=root/'installations/plugins/lazy.nvim' if name=='lazy.nvim' else tmp/'plugins'/name
            actual=git(path,'rev-parse','HEAD');status=git(path,'status','--porcelain','--untracked-files=no')
            assert actual==expected[name]['commit'],(name,actual,expected[name])
            assert not status,(name,status)
            revisions[name]={'url':sources[name]['url'],'commit':actual,'tracked_files_clean':True,'generated_untracked_files':git(path,'ls-files','--others','--exclude-standard').splitlines()}
        report['revisions']=revisions;report['passed']=True
    finally:
        try:n.command('qa!')
        except EOFError:pass
        n.close();a.report.write_text(json.dumps(report,indent=2)+'\n')
print('\n'.join(report['checks']))
