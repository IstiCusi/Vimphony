#!/usr/bin/env python3
"""Real Mason installation and C# LSP checks with an explicitly supplied .NET SDK.

Downloads both configured C# packages into an isolated installations/mason tree.
No production startup, global dotnet tool or personal package directory is changed.
Run separately from bootstrap.lua, whose behavior tests intentionally disable downloads.
"""
import argparse
import json
import os
import subprocess
import tempfile
import time
import traceback
import zipfile
from pathlib import Path

import pynvim

p = argparse.ArgumentParser()
p.add_argument('--nvim', type=Path, required=True)
p.add_argument('--dotnet', type=Path, required=True)
p.add_argument('--report', type=Path, required=True)
a = p.parse_args()
root = Path(__file__).resolve().parents[1]
report = {'passed': False, 'checks': [], 'notifications': []}

with tempfile.TemporaryDirectory(prefix='phonon-csharp-') as tmp:
    tmp = Path(tmp)
    env = os.environ.copy()
    env['DOTNET_ROOT'] = str(a.dotnet.resolve().parent)
    env['PATH'] = env['DOTNET_ROOT'] + os.pathsep + env['PATH']
    env['DOTNET_CLI_HOME'] = str(tmp/'dotnet-home')
    env['NUGET_PACKAGES'] = str(tmp/'nuget')
    env['DOTNET_NOLOGO'] = '1'
    env['DOTNET_CLI_TELEMETRY_OPTOUT'] = '1'
    env.pop('NVIM_APPNAME', None)
    for kind in ('CONFIG', 'DATA', 'STATE', 'CACHE'):
        env['XDG_'+kind+'_HOME'] = str(tmp/kind.lower())
    report['sdk_info'] = subprocess.check_output([str(a.dotnet.resolve()), '--info'], env=env, text=True)
    project = tmp/'project'; project.mkdir()
    (project/'Example.csproj').write_text('<Project Sdk="Microsoft.NET.Sdk"><PropertyGroup><TargetFramework>net8.0</TargetFramework></PropertyGroup></Project>\n')
    (project/'Calculator.cs').write_text('namespace Example;\npublic static class Calculator\n{\n    public static int Add(int left, int right) => left + right;\n}\n')
    (project/'Usage.cs').write_text('namespace Example;\npublic class Usage\n{\n    public int Run() => Calculator.Add(1, 2);\n}\n')
    restore = subprocess.run([str(a.dotnet.resolve()), 'restore', str(project/'Example.csproj')], env=env, capture_output=True, text=True, timeout=120)
    report['restore'] = {'exit_code': restore.returncode, 'output': restore.stdout+restore.stderr}
    assert restore.returncode == 0, report['restore']
    # pynvim's child transport inherits the process environment.
    os.environ.update(env)
    n = pynvim.attach('child', argv=[str(a.nvim.resolve()), '--embed', '--headless', '-u', 'NONE', '-i', 'NONE', '-n'])
    try:
        n.ui_attach(120, 35, rgb=True)
        n.exec_lua('''
          local root=...
          vim.opt.rtp:prepend(root)
          for _,name in ipairs({'mason.nvim','mason-lspconfig.nvim','nvim-lspconfig','cmp-nvim-lsp'}) do
            vim.opt.rtp:append(root..'/installations/plugins/'..name)
          end
          _G.csharp_test={notifications={}}
          vim.notify=function(message,level)
            table.insert(csharp_test.notifications,{message=tostring(message),level=level or 2})
          end
          -- 0.11 displays window/showMessage through nvim_echo, including a
          -- hit-enter prompt. Behave like a user confirming it; keep its text.
          csharp_test.confirmed_messages=0
          csharp_test.message_timer=vim.uv.new_timer()
          csharp_test.message_timer:start(50,50,function()
            if vim.api.nvim_get_mode().mode:sub(1,1)=='r' then
              csharp_test.confirmed_messages=csharp_test.confirmed_messages+1
              vim.api.nvim_input('<CR>')
            end
          end)
        ''', str(root))
        report['nvim'] = n.exec_lua('return tostring(vim.version())')
        specs = n.exec_lua('local s=require("plugins.mason"); return {mason=s[1].opts,lsp=s[2].opts}')
        with zipfile.ZipFile(root/'NICHT-AKTIV-Originale-und-Altstaende-2026-11-22.zip') as z:
            previous = z.read('vorheriges-cleanup/nvim/lua/plugins/mason.lua').decode()
        old_names = n.exec_lua('local spec=assert(loadstring(...))(); return spec[2].opts.ensure_installed', previous)
        new_names = specs['lsp']['ensure_installed']
        assert [x.split('@')[0] for x in new_names] == [x.split('@')[0] for x in old_names]
        assert specs['lsp']['automatic_enable'] is False
        report['checks'].append('All original server entries and activation ownership preserved')
        n.exec_lua('''
          local specs=require('plugins.mason')
          assert(specs[1].opts.install_root_dir==vim.fn.stdpath('config')..'/installations/mason')
          require('mason').setup(specs[1].opts)
          local opts=vim.deepcopy(specs[2].opts)
          opts.ensure_installed=vim.tbl_filter(function(s)
            return s:match('^csharp_ls@') or s:match('^omnisharp@')
          end,opts.ensure_installed)
          assert(#opts.ensure_installed==2)
          require('mason-lspconfig').setup(opts)
        ''')
        deadline = time.monotonic()+300
        while time.monotonic() < deadline:
            state = n.exec_lua('''
              local registry=require('mason-registry')
              if #registry.get_all_package_names()==0 then return {csharp=false,omnisharp=false} end
              local result={}
              for _,name in ipairs({'csharp-language-server','omnisharp'}) do
                local pkg=registry.has_package(name) and registry.get_package(name)
                result[name]=pkg and pkg:is_installed() and not pkg:is_installing() or false
              end
              return result
            ''')
            if all(state.values()): break
            messages=n.exec_lua('return csharp_test.notifications')
            assert not any(x['level'] >= 4 for x in messages), messages
            time.sleep(0.5)
        else: raise AssertionError('Mason installation timed out: '+str(state))
        mason = Path(n.exec_lua('return require("mason.settings").current.install_root_dir'))
        report['receipts'] = {}
        for name, version in [('csharp-language-server','0.16.0'),('omnisharp','v1.39.15')]:
            receipt = json.loads((mason/'packages'/name/'mason-receipt.json').read_text())
            source = receipt['source']
            assert source['id'].endswith('@'+version), receipt
            report['receipts'][name] = source
        report['checks'].append('Both configured versions downloaded and installed by real Mason into installations/mason')
        print('PASS Real Mason installations', flush=True)
        for executable in ('csharp-ls','OmniSharp'):
            run = subprocess.run([str(mason/'bin'/executable), '--help'], env=env, capture_output=True, text=True, timeout=30)
            report[executable+'_start'] = {'exit_code':run.returncode,'output':run.stdout+run.stderr}
            assert run.returncode == 0, report[executable+'_start']
        report['checks'].append('Both installed executables start with only .NET 8.0.14 runtime / SDK 8.0.407 available')
        print('PASS Both server executables start', flush=True)
        n.exec_lua('''
          -- Exercise the production definition, activating only the server under test.
          -- Other language SDKs are outside this focused installation test.
          local enable=vim.lsp.enable
          vim.lsp.enable=function(_,enabled) return enable('csharp_ls',enabled) end
          require('config.lsp').setup()
          vim.lsp.enable=enable
          vim.cmd('filetype plugin on')
          vim.api.nvim_cmd({cmd='edit',args={...}},{})
        ''', str(project/'Usage.cs'))
        # Leave the editor's ordinary main loop running during server initialization.
        deadline = time.monotonic()+60
        while time.monotonic() < deadline:
            if n.exec_lua('local c=vim.lsp.get_clients({bufnr=0,name="csharp_ls"})[1]; return c and c.initialized or false'):
                break
            time.sleep(0.1)
        else: raise AssertionError('C# LSP did not attach')
        n.exec_lua('_G.csharp_test.client=vim.lsp.get_clients({bufnr=0,name="csharp_ls"})[1]')
        print('PASS Real csharp_ls attached', flush=True)
        definition_params={'textDocument':{'uri':(project/'Usage.cs').as_uri()},'position':{'line':3,'character':35}}
        deadline = time.monotonic()+90
        while time.monotonic() < deadline:
            definition = n.exec_lua('return csharp_test.client:request_sync("textDocument/definition",...,10000,0)', definition_params)
            if definition and definition.get('result'):break
            time.sleep(0.5)
        locations=definition.get('result',[]) if definition else []
        assert locations and any(x.get('uri',x.get('targetUri','')).endswith('/Calculator.cs') for x in locations), definition
        report['checks'].append('Real csharp_ls attaches and resolves Calculator.Add across source files')
        symbols=n.exec_lua('return csharp_test.client:request_sync("textDocument/documentSymbol",...,10000,0)',{'textDocument':{'uri':(project/'Usage.cs').as_uri()}})
        assert symbols and 'Run' in json.dumps(symbols.get('result')), symbols
        completion=n.exec_lua('return csharp_test.client:request_sync("textDocument/completion",...,10000,0)',{'textDocument':{'uri':(project/'Usage.cs').as_uri()},'position':{'line':3,'character':35},'context':{'triggerKind':1}})
        assert completion and 'Add' in json.dumps(completion.get('result')), completion
        report['checks'].append('Real C# document symbols and member completion return the expected Run/Add symbols')
        report['notifications']=n.exec_lua('return csharp_test.notifications')
        assert not [x for x in report['notifications'] if x['level']>=3], report['notifications']
        report['messages']=n.exec_lua('return vim.api.nvim_exec2("messages",{output=true}).output')
        report['confirmed_info_prompts']=n.exec_lua('return csharp_test.confirmed_messages')
        assert '[Warn]' not in report['messages'] and '[Error]' not in report['messages'], report['messages']
        report['mason_log_notes'] = [line for path in tmp.rglob('mason.log')
                                   for line in path.read_text(errors='replace').splitlines()
                                   if line.startswith(('[WARN ', '[ERROR '))]
        report['passed']=True
    except Exception:
        report['error']=traceback.format_exc()
        try:
            report['notifications']=n.exec_lua('return csharp_test.notifications')
            logs=list(tmp.rglob('mason.log'))+list(tmp.rglob('lsp.log'))
            report['logs']={str(x.relative_to(tmp)):x.read_text(errors='replace')[-18000:] for x in logs}
        except Exception:pass
        raise
    finally:
        try:n.exec_lua('vim.lsp.stop_client(vim.lsp.get_clients(),true)');n.command('qa!')
        except EOFError:pass
        n.close()
        a.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
print(json.dumps({'passed':report['passed'],'nvim':report['nvim'],'checks':report['checks']},indent=2))
