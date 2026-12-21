aa = aa or {}
aa.help = aa.help or {}

-- '' = {alias = '', settings_update = false, about = ''},
local help_commands = {
  ['help']   = {command = 'help',   alias = 'h', settings_update = false, about = 'Show all available commands'},
  ['clear']  = {command = 'clear',  alias = 'c', settings_update = false, about = 'Clears the banner on the screen in case it gets stuck'},
  ['reload'] = {command = 'reload', alias = 'r', settings_update = false, about = 'Reloads the AitaAxed add-on. Same as lua r AitaAxed'},
  ['unload'] = {command = 'unload', alias = 'u', settings_update = false, about = 'Unloads the AitaAxed add-on. Same as lua u AitaAxed'},
  ['test']   = {command = 'test',   alias = nil, settings_update = false, about = 'Shows a test text on screen so you can position it easier'},
  ['pos']         = {command = 'pos',         alias = nil,   settings_update = true, about = 'Sets the box position. e.g. "aa pos x 800" or "aa pos y 50". x is ignored while auto_centre is on'},
  ['auto_centre'] = {command = 'auto_centre', alias = 'ac',  settings_update = true, about = 'Centres the box horizontally. "aa ac on", "aa ac off", or "aa ac" to toggle'},
  ['party']       = {command = 'party',       alias = 'p',   settings_update = true, about = 'Posts abilities to party chat. "aa party on", "aa party off", or "aa party" to toggle'},
  ['duration']    = {command = 'duration',    alias = 'd',   settings_update = true, about = 'Seconds the box stays on screen, 0 = until the next ability. e.g. "aa duration 8"'},
  ['colour']      = {command = 'colour',      alias = 'col', settings_update = true, about = 'Text colour mode: static (fixed colours), random (stand-alone abilities get a new colour each time), white. e.g. "aa col random"'},
}

local help_commands_by_alias = {}
for key, data in pairs(help_commands) do
  if data.alias then
    help_commands_by_alias[data.alias] = key
  end
end


--  Get help text for a specific command or alias
aa.help.get_help_for = function(command)
  local data = aa.help.get_data_for_command_or_alias(command)

  -- If still not found, return nil or error message
  if not data then
    return "No help available for '" .. command .. "'."
  end

  return aa.help.form_help_text(data)
end


--  Show all available commands as a table, sorted by command (the console is mono-spaced)
aa.help.show_available_commands = function()
  local keys = {}
  for key in pairs(help_commands) do keys[#keys + 1] = key end
  table.sort(keys)

  local cmd_w, alias_w = #'Command', #'Alias'
  for _, key in ipairs(keys) do
    cmd_w   = math.max(cmd_w, #key)
    alias_w = math.max(alias_w, #(help_commands[key].alias or '-'))
  end

  local row = '%-' .. cmd_w .. 's  %-' .. alias_w .. 's  %s'
  local lines = {
    '',
    row:format('Command', 'Alias', 'Description'),
    row:format(('-'):rep(cmd_w), ('-'):rep(alias_w), ('-'):rep(#'Description')),
  }
  for _, key in ipairs(keys) do
    local data = help_commands[key]
    lines[#lines + 1] = row:format(data.command, data.alias or '-', data.about)
  end

  return table.concat(lines, '\n')
end


--  Construct help text for a piece of data and format depending on if it has an alias or not
aa.help.form_help_text = function(data)
    local help_text = ''
    if data.alias then
      help_text = string.format("%s (%s): %s", data.command, data.alias, data.about)
    else
      help_text = string.format("%s: %s", data.command, data.about)
    end
    return help_text
end


--  Returns true if the command or alias has an update function associated with it
aa.help.contains_update_function = function(command)
  local data = aa.help.get_data_for_command_or_alias(command)
  if data then
    return data.settings_update
  else
    return false
  end
end


--  Get the data for a command or alias
aa.help.get_data_for_command_or_alias = function(command)
  command = command:lower()
  local data = help_commands[command]

  -- If not found, try alias
  if not data then
      local realKey = help_commands_by_alias[command]
      if realKey then
          data = help_commands[realKey]
      end
  end

  return data
end
