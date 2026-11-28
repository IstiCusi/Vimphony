#!/usr/bin/env python3
"""Real parser download, generation, compilation and loading in an isolated editor.

Unlike tests/bootstrap.lua, this test permits parser downloads. It uses the
actual Treesitter plugin spec, with only ensure_installed redirected to an
explicit synchronous installation so failures cannot finish after the test.
"""
import argparse
import json
import os
import subprocess
import tempfile
from pathlib import Path

p = argparse.ArgumentParser()
p.add_argument('--nvim', required=True, type=Path)
p.add_argument('--cli', required=True, type=Path)
p.add_argument('--plugin', type=Path)
p.add_argument('--languages', nargs='+', default=['latex'])
p.add_argument('--report', required=True, type=Path)
p.add_argument('--parser-dir', type=Path)
p.add_argument('--reproduce-old', action='store_true')
p.add_argument('--allow-known-deprecation', action='store_true')
args = p.parse_args()
root = Path(__file__).resolve().parents[1]
plugin = (args.plugin or root/'installations/plugins/nvim-treesitter').resolve()
with tempfile.TemporaryDirectory(prefix='phonon-parser-install-') as tmp:
    tmp = Path(tmp)
    bin_dir = tmp/'bin'; bin_dir.mkdir()
    (bin_dir/'tree-sitter').symlink_to(args.cli.resolve())
    parser_dir = (args.parser_dir or tmp/'parsers').resolve(); parser_dir.mkdir(parents=True,exist_ok=True)
    env = os.environ.copy()
    env['PATH'] = str(bin_dir)+os.pathsep+env['PATH']
    for kind in ('CONFIG','DATA','STATE','CACHE'):
        env['XDG_'+kind+'_HOME'] = str(tmp/kind.lower())
    env.pop('NVIM_APPNAME',None)
    code = '''
local root, plugin, output, langs, report_path, old, allow_known = unpack(vim.json.decode(vim.env.PARSER_TEST_OPTIONS))
vim.opt.rtp:prepend(root)
vim.opt.rtp:append(plugin)
vim.opt.rtp:prepend(output)
vim.fn.mkdir(vim.fn.stdpath('data'),'p') -- Keep each download cache isolated.
local report = { nvim=tostring(vim.version()), cli=vim.fn.system({'tree-sitter','--version'}):gsub('%s+$',''),
  checks={}, notifications={}, deprecations={} }
local notify = vim.notify
vim.notify = function(msg,level,opts)
  table.insert(report.notifications,{message=tostring(msg),level=level or 2})
  return notify(msg,level,opts)
end
local deprecate=vim.deprecate
vim.deprecate=function(...)
  table.insert(report.deprecations,{...})
  report.deprecation_trace=debug.traceback()
  return deprecate(...)
end
local ok,err=xpcall(function()
  require('config.compat').check_version()
  local configs=require('nvim-treesitter.configs')
  local setup=configs.setup
  configs.setup=function(opts)
    opts.ensure_installed={}
    opts.parser_install_dir=output
    return setup(opts)
  end
  require('plugins.treesitter').config()
  configs.setup=setup
  local installer=require('nvim-treesitter.install')
  if old then installer.ts_generate_args=nil end
  for _,lang in ipairs(langs) do
    installer.commands.TSInstallSync['run!'](lang)
    assert(vim.fn.filereadable(output..'/parser/'..lang..'.so')==1,'parser not installed: '..lang)
    vim.treesitter.language.add(lang,{path=output..'/parser/'..lang..'.so'})
    if lang=='latex' then
      local sample='\\\\documentclass{article}\\n\\\\begin{document}Hello $x^2$.\\\\end{document}\\n'
      local tree=vim.treesitter.get_string_parser(sample,'latex'):parse()[1]
      assert(not tree:root():has_error(),'LaTeX sample has parse errors')
      require('vim.treesitter.query').get('latex','highlights')
    end
    table.insert(report.checks,'Downloaded, compiled and loaded '..lang)
  end
  report.deprecation_free=(#report.deprecations==0)
  report.functional_passed=true
  report.known_upstream_deprecation=false
  if not report.deprecation_free then
    local commit=vim.fn.system({'git','-C',plugin,'rev-parse','HEAD'}):gsub('%s+$','')
    local known=commit=='cf12346a3414fa1b06af75c79faebe7f76df080a'
    for _,entry in ipairs(report.deprecations) do known=known and (entry[1]=='vim.validate' or entry[1]=='vim.validate{<table>}') end
    known=known and report.deprecation_trace:find('nvim%-treesitter/install.lua')~=nil
    report.known_upstream_deprecation=known
    assert(allow_known and known, 'Parser installation called a deprecated API')
  end
  for _,message in ipairs(report.notifications) do assert(message.level<3,message.message) end
end,debug.traceback)
report.passed=ok;report.error=not ok and err or nil
report.arguments=require('nvim-treesitter.install').ts_generate_args
report.messages=vim.api.nvim_exec2('messages',{output=true}).output
vim.fn.writefile({vim.json.encode(report)},report_path)
if ok then vim.cmd.qa() else print(err);vim.cmd.cquit() end
'''
    script=tmp/'install.lua'; script.write_text(code)
    env['PARSER_TEST_OPTIONS']=json.dumps([str(root),str(plugin),str(parser_dir),args.languages,str(args.report.resolve()),args.reproduce_old,args.allow_known_deprecation])
    result=subprocess.run([str(args.nvim.resolve()),'--headless','-u','NONE','-i','NONE','-l',str(script)],env=env,capture_output=True,text=True)
    print(result.stdout,end='');print(result.stderr,end='')
    if args.report.exists():
        report=json.loads(args.report.read_text())
        args.report.write_text(json.dumps(report,indent=2)+'\n')
    raise SystemExit(result.returncode)
