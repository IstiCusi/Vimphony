#!/usr/bin/env python3
"""Fresh remote Lazy bootstrap using the actual configuration module and lockfile."""
import argparse,os,json,tempfile,subprocess,shutil
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--nvim',required=True,type=Path);p.add_argument('--report',required=True,type=Path);a=p.parse_args()
r=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='phonon-bootstrap-') as t:
 t=Path(t);cfg=t/'config/nvim';(cfg/'lua/config').mkdir(parents=True);(cfg/'lua/plugins').mkdir()
 shutil.copy2(r/'lua/config/lazy.lua',cfg/'lua/config/lazy.lua');shutil.copy2(r/'lazy-lock.json',cfg/'lazy-lock.json')
 (cfg/'lua/plugins/minimal.lua').write_text('return {}\n')
 env=os.environ.copy();env.pop('NVIM_APPNAME',None)
 for kind in ('CONFIG','DATA','STATE','CACHE'):env['XDG_'+kind+'_HOME']=str(t/kind.lower())
 script=t/'run.lua';script.write_text('vim.go.loadplugins=true;vim.opt.rtp:prepend(vim.fn.stdpath("config"));require("config.lazy");vim.cmd.qa()')
 q=subprocess.run([str(a.nvim.resolve()),'--headless','-u','NONE','-l',str(script)],env=env,capture_output=True,text=True,timeout=180)
 plugin=cfg/'installations/plugins/lazy.nvim';actual=subprocess.check_output(['git','-C',str(plugin),'rev-parse','HEAD'],text=True).strip()
 expected=json.loads((r/'lazy-lock.json').read_text())['lazy.nvim']['commit']
 report={'passed':q.returncode==0 and actual==expected,'actual':actual,'expected':expected,'messages':q.stdout+q.stderr,'scope':'Real first-time Lazy bootstrap with minimal empty plugin spec; actual config.lazy module and lockfile'}
 a.report.write_text(json.dumps(report,indent=2)+'\n');assert report['passed'],report
 print('PASS first-time bootstrap installs the exact locked Lazy revision')
