from pathlib import Path
import sys,json,traceback,subprocess,argparse
root=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--nvim',required=True,type=Path);p.add_argument('--clangd',required=True,type=Path);p.add_argument('--report',required=True,type=Path);args=p.parse_args()
from support import Editor
report={'passed':False,'steps':[],'messages':[],'overrides':[]}
editor=None
try:
    editor=Editor(args.nvim.resolve(),args.clangd.resolve(),report,scratch=True)
    e=editor
    path=e.lua("return vim.uv.fs_realpath(require('lazy.core.config').plugins['nvim-treesitter'].dir)")
    assert path==str(root/'installations/plugins/nvim-treesitter'),path
    report['plugin_path']=path
    report['nvim']=e.lua('return tostring(vim.version())')
    e.lua('''
      local original=vim.deprecate
      _G.audit_deprecation_traces={}
      vim.deprecate=function(...)
        table.insert(audit_deprecation_traces,debug.traceback())
        return original(...)
      end
    ''')
    samples={
      'c':'int add(int left, int right) {\n  return left + right;\n}\n',
      'zig':'const std = @import("std");\npub fn main() void {}\n',
      'lua':'local x = 1\nprint(x)\n',
      'markdown':'# Heading\n\n```c\nint value;\n```\n',
      'norg':'* Heading\n\n- ( ) Task\n',
    }
    for language,source in samples.items():
        extension='md' if language=='markdown' else language
        e.edit(e.project/f'probe.{extension}',source)
        outcome=e.lua('''
          local lang=...
          local parser=vim.treesitter.get_parser(0,lang)
          local tree=parser:parse()[1]
          local q=vim.treesitter.query.get(lang,'highlights')
          local captures=0
          for _ in q:iter_captures(tree:root(),0,0,-1) do captures=captures+1 end
          return {parse_error=tree:root():has_error(),captures=captures,
            highlighting=vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()]~=nil}
        ''',language)
        assert not outcome['parse_error'],(language,outcome)
        assert outcome['highlighting'] and outcome['captures']>0,(language,outcome)
        report['steps'].append({'language':language,**outcome})
    assert e.map(' otd')
    e.n.current.window.cursor=(3,0)
    e.keys(' otd')
    assert '(x) Task' in '\n'.join(e.n.current.buffer[:]),e.n.current.buffer[:]
    report['steps'].append('Neorg task toggled with configured Space otd')
    e.edit(e.project/'probe.c')
    assert not e.map(' otd')
    e.n.current.window.cursor=(2,10)
    e.keys('<C-Space>')
    def selection():
        return e.lua("return {mode=vim.fn.mode(),start=vim.fn.getpos('v'),finish=vim.fn.getpos('.')}")
    first=selection()
    assert first['mode']=='v',first
    e.keys('<C-Space>')
    second=selection()
    assert second!=first,(first,second)
    e.keys('<BS>')
    third=selection()
    assert third==first,(first,second,third)
    report['steps'].append({'selection_start':first,'selection_expanded':second,'selection_shrunk':third})
    e.keys('<Esc>')
    # The existing query test is a standalone test, with its own empty error history.
    # Keep its original assertions and execute it as designed.
    query_test=subprocess.run([str(args.nvim.resolve()),
        '--headless','-u','NONE','-l','tests/treesitter.lua'],cwd=root,text=True,capture_output=True)
    report['query_test']={'returncode':query_test.returncode,'output':query_test.stdout+query_test.stderr}
    assert query_test.returncode==0,report['query_test']
    report['steps'].append('Markdown/C and HTML/JavaScript injections plus query predicates passed')
    report['deprecation_traces']=e.lua('return audit_deprecation_traces')
    e.close();editor=None
    assert not report.get('editor_errors'),report.get('editor_errors')
    # This audit answers functional compatibility; retain deprecations separately.
    # It is not the release gate which requires deprecation-free operation.
    report['deprecation_free']=not bool(report.get('deprecations'))
    bad=[m for m in report['messages'] if m['level']>=3]
    assert not bad,bad
    report['scope']='Functional compatibility, with deprecation findings retained separately'
    report['passed']=True
except Exception:
    report['error']=traceback.format_exc()
finally:
    if editor:
        editor.close()
    args.report.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))
sys.exit(0 if report['passed'] else 1)
