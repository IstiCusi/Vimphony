-- Variable editing for the pinned dap-ui component interface. No plugin files
-- are modified. Scope/watch child values use Neovim's existing input provider.
local M = {}
local installed=false
local dap

---Explain only known write restrictions; const in a type name is insufficient.
---@param variable table Actual DAP variable, including optional presentationHint.
---@param session? table Current DAP session.
---@return string? reason Nil means that an edit can be attempted, not guaranteed.
---@return string? label Short explanation rendered beside a disabled value.
local function read_only(variable,session)
  for _,attribute in ipairs(variable.presentationHint and variable.presentationHint.attributes or {}) do
    if attribute=='readOnly' then return 'Vom Debugger als nur lesbar gemeldet.','nur lesen' end
  end
  if variable.value=='<optimized out>' or variable.value=='<unavailable>' or variable.value=='<not available>' then
    return 'Für diesen Wert ist kein zugänglicher Laufzeitspeicher vorhanden.','nicht verfügbar'
  end
  if not session or session.closed or not session.initialized or not session.stopped_thread_id then
    return 'Das Programm muss an einer Codezeile angehalten sein.','nicht angehalten'
  end
  local capabilities=session.capabilities or {}
  if not (capabilities.supportsSetExpression and variable.evaluateName) and not capabilities.supportsSetVariable then
    return 'Dieser Debug-Adapter unterstützt das Ändern dieses Werts nicht.','nur lesen'
  end
end
M.read_only=read_only

local function message(error)
  if type(error)=='string' then return error end
  local ok,text=pcall(require('dapui.util').format_error,error)
  return ok and text or type(error)=='table' and (error.message or vim.inspect(error)) or tostring(error)
end

---Create the component used for variables and expanded watch children.
---@param client table The dap-ui request/listener client created by setup().
---@param refresh function Schedule rendering through dap-ui's existing loop.
---@return table component Render callback with the same pinned interface.
function M.component(client,refresh)
  local util,config,nio=require('dapui.util'),require('dapui.config'),require('nio')
  local expanded,previous,errors,cache={},{},{},{}
  local editing=false
  local function context()
    local session=dap.session()
    return {session=session,frame=session and session.current_frame,
      stop=client.lib.step_number(),thread=session and session.stopped_thread_id}
  end
  local function same(saved)
    local now=context()
    return saved.session and now.session==saved.session and not saved.session.closed
      and now.thread~=nil and now.thread==saved.thread and saved.frame and now.frame
      and now.frame.id==saved.frame.id and now.stop==saved.stop
  end
  local function notice(text,level)vim.notify('Vimphony: '..text,level or vim.log.levels.INFO)end
  local function edit(reference,variable,path)
    local saved=context()
    local reason=read_only(variable,saved.session)
    if reason then notice('Wert '..variable.name..' nicht änderbar: '..reason,vim.log.levels.WARN);return end
    if editing then notice('Die Werteingabe ist bereits geöffnet. Enter übernimmt; Esc bricht ab.');return end
    local target=vim.deepcopy(variable)
    local name=target.evaluateName or target.name
    editing=true
    vim.schedule(function()
      if not same(saved) then editing=false;notice('Werteingabe verworfen: Die Debug-Position hat sich geändert.');return end
      vim.ui.input({prompt='Neuer Wert für '..vim.fn.strcharpart(name,0,60)..': ',default=target.value or '',kind='vimphony-debug-value'},function(value)
        editing=false
        if value==nil then return end -- Escape must issue no DAP write request.
        if not same(saved) then notice('Änderung verworfen: Sitzung oder Codeposition wurde geändert.',vim.log.levels.WARN);return end
        if value=='' then notice('Kein Wert eingegeben; es wurde nichts geändert.',vim.log.levels.WARN);return end
        nio.run(function()
          if not same(saved) then return end
          local backend=saved.session.config and saved.session.config.type
          if (backend=='cppdbg' or backend=='gdb') and (target.type=='bool' or target.type=='_Bool') then
            if value=='true' then value='1' elseif value=='false' then value='0' end
          end
          local ok,result=pcall(function()
            local capabilities=saved.session.capabilities
            if capabilities.supportsSetVariable and reference then
              return client.request.setVariable({variablesReference=reference,name=target.name,value=value})
            end
            return client.request.setExpression({expression=target.evaluateName,value=value,frameId=saved.frame.id})
          end)
          if not same(saved) then return end
          if not ok then
            errors[path]=message(result)
            notice('Änderung von '..name..' abgelehnt: '..errors[path],vim.log.levels.WARN)
            refresh();return
          end
          errors={}
          -- Refresh scopes and watches from the same stopped frame, without a
          -- source jump or stepping the program. External listeners also see it.
          saved.session:request('scopes',{frameId=saved.frame.id},function(error)
            if error and same(saved) then notice('Wert geändert; Ansicht konnte nicht aktualisiert werden: '..message(error),vim.log.levels.WARN)end
          end)
          refresh()
          notice('Geändert: '..name..' = '..(result.value or value))
        end)
      end)
    end)
  end
  client.listen.stopped(function()errors={};cache={}end)
  local function render(canvas,parent,reference,indent,depth)
    indent=indent or 0;depth=depth or 0
    if depth>32 then canvas:write(string.rep(' ',indent)..'Weitere Zeigerebenen sind begrenzt.\n',{group='Comment'});return end
    local session=dap.session()
    local variables
    if session and session.stopped_thread_id then
      local ok,response=pcall(client.request.variables,{variablesReference=reference})
      if ok then variables=response.variables or {};cache[reference]=variables end
    else variables=cache[reference] end
    if not variables then return end
    if config.render.sort_variables then table.sort(variables,config.render.sort_variables)end
    for _,variable in ipairs(variables) do
      local path=parent..'.'..variable.name
      local children=(variable.variablesReference or 0)>0
      local reason,label=read_only(variable,session)
      local color=reason and 'VimphonyDebugReadOnly' or previous[path] and previous[path]~=variable.value and 'DapUIModifiedValue' or 'DapUIValue'
      previous[path]=variable.value
      canvas:write(string.rep(' ',indent))
      canvas:write({{children and config.icons[expanded[path] and 'expanded' or 'collapsed'] or ' ',group='DapUIDecoration'},' ',{variable.name,group='DapUIVariable'}})
      local kind=util.render_type(variable.type)
      if kind~='' then canvas:write({' ',{kind,group='DapUIType'}})end
      if (variable.value or '')~='' then canvas:write(' = ') end
      local values=util.format_value(canvas:line_width(),variable.value or '')
      if #values==0 then values={''}end
      for index,line in ipairs(values) do
        canvas:add_mapping('edit',function()edit(reference,variable,path)end)
        if children then
          canvas:add_mapping('expand',function()expanded[path]=not expanded[path];refresh()end)
        end
        if variable.evaluateName then
          canvas:add_mapping('repl',function()util.send_to_repl(variable.evaluateName)end)
          canvas:add_mapping('watch',function()util.send_to_watches(variable.evaluateName)end)
        end
        canvas:write(line,{group=color})
        if reason and index==#values then canvas:write(' ['..label..']',{group='VimphonyDebugReadOnly'})end
        canvas:write('\n')
      end
      if errors[path] then canvas:write(string.rep(' ',indent+2)..'Änderung abgelehnt: '..errors[path]..'\n',{group='DiagnosticWarn'})end
      if expanded[path] and children then render(canvas,path,variable.variablesReference,indent+config.render.indent,depth+1)end
    end
  end
  return {render=render}
end

---Install before dap-ui.setup(); the GUI keeps its windows and normal mappings.
---@param client table Loaded nvim-dap module.
function M.install(client)
  dap=client
  if installed then return end
  installed=true
  package.loaded['dapui.components.variables']=M.component
  local function colors()vim.api.nvim_set_hl(0,'VimphonyDebugReadOnly',{fg='#8c8c8c',default=true})end
  colors()
  vim.api.nvim_create_autocmd('ColorScheme',{group=vim.api.nvim_create_augroup('VimphonyDebugVariables',{clear=true}),callback=colors})
end
return M
