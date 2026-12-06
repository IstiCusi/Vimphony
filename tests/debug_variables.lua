-- Controlled adapter cases plus real canvas/highlights. Real GDB/UI cases are
-- recorded separately; adapter capabilities alone are not a successful write.
local root=assert(vim.env.VIMPHONY_TEST_ROOT)
vim.opt.rtp:prepend(root)
for _,name in ipairs({'nvim-dap','nvim-dap-ui','nvim-nio'})do vim.opt.rtp:append(assert(vim.env.VIMPHONY_TEST_PLUGINS)..'/'..name)end
local report={ok=false,checks={}}
local function check(name,value)assert(value,name);report.checks[#report.checks+1]=name end
local ok,failure=xpcall(function()
 require('dapui.config').setup({})
 local M=require('config.debug_variables')
 local session={config={type='cppdbg'},initialized=true,stopped_thread_id=1,current_frame={id=5},capabilities={supportsSetVariable=true,supportsSetExpression=true}}
 local current=session
 M.install({session=function()return current end})
 local pending,requests,refresh,step,nil_input={}, {},0,1,false
 local notifications={};vim.notify=function(text,level)notifications[#notifications+1]={text=text,level=level}end
 vim.ui.input=function(opts,callback)pending={opts=opts,callback=callback}end
 local list={
  {name='number',value='12',type='int',variablesReference=0,evaluateName='number'},
  {name='fixed',value='42',type='int',variablesReference=0,presentationHint={attributes={'readOnly'}}},
  {name='gone',value='<optimized out>',type='int',variablesReference=0},
  {name='pointer',value='0x1234',type='int *',variablesReference=2,evaluateName='pointer'},
  {name='const_pointer',value='0x5678',type='const char *',variablesReference=0,evaluateName='const_pointer'}}
 local client={lib={step_number=function()return step end},listen=setmetatable({},{__index=function()return function()end end}),request={}}
 client.request.variables=function(args)return {variables=args.variablesReference==1 and list or {{name='*pointer',value='12',type='int',variablesReference=0}}}end
 client.request.setVariable=function(args)
  requests[#requests+1]={command='setVariable',args=args}
  if args.value=='invalid' then error({message='Invalid expression for int',body={}})end
  return {value=args.value}
 end
 client.request.setExpression=function(args)requests[#requests+1]={command='setExpression',args=args};return {value=args.value}end
 session.request=function(_,command,args,callback)requests[#requests+1]={command=command,args=args};callback(nil,{})end
 local component=M.component(client,function()refresh=refresh+1 end)
 local function canvas()
  local value=require('dapui.render.canvas').new();component.render(value,'Locals',1,2);return value
 end
 local function edit(row)
  pending={};local c=canvas();c.mappings.edit[row][1]();vim.wait(30,function()return pending.callback~=nil end,2)
 end
 local function accept(value)
  pending.callback(value);vim.wait(50,function()return false end,2)
 end
 local c=canvas();local text=table.concat(c.lines,'\n')
 check('known readonly and optimized values have explicit labels',text:find('42 [nur lesen]',1,true)and text:find('<optimized out> [nicht verfügbar]',1,true))
 local gray=0;for _,mark in ipairs(c.matches)do if mark[1]=='VimphonyDebugReadOnly'then gray=gray+1 end end
 check('noneditable values use the read-only highlight',gray>=2)
  check('readonly values have a genuine gray color independent of theme comment colors',vim.api.nvim_get_hl(0,{name='VimphonyDebugReadOnly',link=false}).fg==0x8c8c8c)
 check('const in a pointer target type does not imply that the pointer address is readonly',M.read_only(list[5],session)==nil)
 edit(2);check('readonly edit opens no input and sends no write',not pending.callback and #requests==0)
 edit(3);check('optimized-out edit opens no input and sends no write',not pending.callback and #requests==0)
 edit(1);check('the value editor has a named prompt and the existing value',pending.opts.prompt:find('number',1,true)and pending.opts.default=='12')
 local before=table.concat(canvas().lines,'\n');accept(nil)
 check('Escape sends no adapter request',#requests==0)
 check('cancelled editing leaves canvas rows unchanged',table.concat(canvas().lines,'\n')==before)
 edit(1);accept('500')
 check('a scoped edit uses the exact container and variable instead of screen-column parsing',requests[1].command=='setVariable'and requests[1].args.variablesReference==1 and requests[1].args.name=='number'and requests[1].args.value=='500')
 check('a successful write refreshes scopes in the same frame',requests[2].command=='scopes'and requests[2].args.frameId==5)
 requests={};edit(1);accept('')
 check('empty input is rejected without a write',#requests==0)
 edit(1);session.current_frame={id=6};accept('700')
 check('changing frames while input is open discards the edit',#requests==0)
 edit(1);step=step+1;accept('700')
 check('a different stop at the same frame ID discards the edit',#requests==0)
 edit(1);current={initialized=true,stopped_thread_id=1,current_frame={id=6},capabilities=session.capabilities};accept('700')
 check('a replacement session cannot receive an old edit',#requests==0)
 current=session;edit(1);session.stopped_thread_id=nil;accept('700')
 check('resuming during input prevents a later write',#requests==0)
 session.stopped_thread_id=1
 edit(1);accept('invalid');text=table.concat(canvas().lines,'\n')
 check('an adapter rejection remains visible beside the affected value',text:find('Änderung abgelehnt: Invalid expression for int',1,true))
 check('invalid input does not permanently classify an editable value as readonly',M.read_only(list[1],session)==nil)
 requests={};list[1].type='bool';edit(1);accept('true')
 check('GDB boolean true uses a numeric value compatible with C and Zig',requests[1].args.value=='1')
 requests={};edit(1);accept('false')
 check('GDB boolean false uses a numeric value compatible with C and Zig',requests[1].args.value=='0')
 list[1].type='int';requests={};session.capabilities.supportsSetVariable=false
 edit(1);accept('99')
 check('adapters with only setExpression receive the captured expression and frame',requests[1].command=='setExpression'and requests[1].args.expression=='number'and requests[1].args.frameId==6)
 session.capabilities.supportsSetExpression=false;requests={};edit(1)
 check('an adapter without write support exposes readonly values without an input',not pending.callback and #requests==0 and M.read_only(list[1],session)~=nil)
 check('a read-only pointer does not implicitly make its pointee readonly',M.read_only({name='*p',value='1'}, {initialized=true,stopped_thread_id=1,capabilities={supportsSetVariable=true}})==nil)
end,debug.traceback)
report.ok=ok;if not ok then report.error=failure end
vim.fn.writefile({vim.json.encode(report)},assert(vim.env.VIMPHONY_TEST_REPORT))
if not ok then error(failure)end
print('PASS '..#report.checks..' variable input checks')
vim.cmd('qa!')
