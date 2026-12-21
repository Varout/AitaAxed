--[[

Copyright © 2025, Varrout of Phoenix
GitHub: https://github.com/Varout/AitaAxed
React: Copyright © 2016, Sammeh of Quetzalcoatl
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

  * Redistributions of source code must retain the above copyright
    notice, this list of conditions and the following disclaimer.
  * Redistributions in binary form must reproduce the above copyright
    notice, this list of conditions and the following disclaimer in the
    documentation and/or other materials provided with the distribution.
  * Neither the name of AitaAxed nor the
    names of its contributors may be used to endorse or promote products
    derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL Varrout BE LIABLE FOR ANY
DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

Information on Development for Windower can be found here: https://github.com/Windower/Lua/wiki

]]

_addon.name     = 'AitaAxed'
_addon.author   = 'Varout'
_addon.thanks   = 'Carbonite, The Shed, Artimus'
_addon.version  = '0.6'
_addon.commands = {'AitaAxed', 'aa'}

-- Version: 0.6:
--  Ability to update settings from in-game: pos, auto_centre, party, duration, colour
--  colour_mode replaces use_colours: static, random (stand-alone abilities never repeat the last colour), white
--  Ability to toggle showing ability information in Party chat (aa party)
--  Misc optimisations & clean-up

require('chat')
require('sets')
require('strings')
require('tables')
local config = require('config')
local res = require('resources')
local texts = require('texts')

--  AitaAxed Included Scripts
require('scripts/core')  -- Developed by: https://github.com/Kaiconure/
require('scripts/help')
require('scripts/objects')
require('scripts/migrator')

local ui_info_box
local ui_info_shown = false
local ui_display_start = nil
local last_random_colour = nil  -- colour_mode 'random': never repeat the previous colour

math.randomseed(os.time())  -- otherwise "random" colours repeat the same sequence every load

aa.migrator.migrate_settings()  -- before config.load: upgrades a 0.4/0.5 settings.xml once
local settings = config.load(aa.objects.get_settings_defaults())
local ui_config = aa.objects.get_ui_config(settings)
local base_x_pos = tonumber(ui_config.pos.x)
ui_info_box = texts.new(ui_config)  -- created once and reused; a new one per banner leaked text objects

--  config reloads settings on load/login/logout (character section merges in at login).
--  Re-apply to the existing box; never texts.new here, it would leak a text object each time.
config.register(settings, function(s)
  ui_config = aa.objects.get_ui_config(s)
  base_x_pos = tonumber(ui_config.pos.x)
  ui_info_box:size(ui_config.text.size)
  ui_info_box:bg_alpha(ui_config.bg.alpha)
  ui_info_box:pad(ui_config.padding)
end)

local element_colour_map = aa.objects.get_element_colour_map()
local RANDOM = aa.objects.get_random_str_value()

local standard_ability_map = aa.objects.get_standard_ability_map()
local double_weakness_map = aa.objects.get_double_weakness_map()
local gartell_map = aa.objects.get_gartell_map()


--[[
  Applying the text colour to a given string
]]
function apply_text_colour(text_to_display, colour_to_use)
  if settings.font.colour_mode == 'white' then
    return text_to_display
  end

  local rbg_colour_code = element_colour_map[colour_to_use]
  return '\\cs' .. rbg_colour_code .. text_to_display .. '\\cr'
end


--[[
  Text formatting for: double_weakness_map
]]
function format_text_aita(actor_name, ability_name)
  local ability_info = double_weakness_map[actor_name][ability_name]
  local element_str_nuke = ability_info['element']
  local element_str_sc   = ability_info['skillchain']

  local display_text = ''
  if settings.show_ability_name then
    display_text = display_text .. ability_name .. ' | '
  end

  display_text = display_text .. apply_text_colour(element_str_nuke, element_str_nuke) .. '/' .. element_str_sc

  return display_text
end


--[[
  Text formatting for: gartell_map
]]
function format_text_gartell(actor_name, ability_name)
  local element_str = gartell_map[actor_name][ability_name]
  local display_text = 'Hands: ' .. apply_text_colour(element_str, element_str)

  return display_text
end


--[[
  Text formatting for: standard_ability_map
]]
function format_text_standard(actor_name, ability_name)
  local element_str = standard_ability_map[actor_name][ability_name]
  if element_str == RANDOM or settings.font.colour_mode == 'random' then
    element_str = aa.objects.get_random_colour(last_random_colour)
    last_random_colour = element_str
  end

  return apply_text_colour(ability_name, element_str)
end


--[[
  If the UI is up, hide it
]]
function aa_ui_hide()
  ui_info_box:hide()
  ui_info_shown = false
end

--[[
  Set up text with colours and displays it on screen.
]]
function aa_ui_display(text_to_display)
  aa_ui_hide()

  local x_pos = base_x_pos
  local y_pos = ui_config.pos.y
  local padding = ui_config.padding * 2

  local windower_settings = windower.get_windower_settings()

  ui_info_box:text(text_to_display)

  local display_text_length = ux.core.MeasureTextElement(ui_info_box).w + padding

  if settings.auto_centre then
    x_pos = (windower_settings.ui_x_res - display_text_length) / 2.0

  else
    --  Line the right side of the text box up with the right side of your game
    local x_pos_end = x_pos + display_text_length
    if (x_pos_end > windower_settings.ui_x_res) then
      x_pos = windower_settings.ui_x_res - display_text_length
    end

  end

  ui_info_box:pos(x_pos, y_pos)
  ui_info_box:show()
  ui_display_start = os.clock()
  ui_info_shown = true
end


--[[
  Outputs information about the ability to Party chat
]]
function output_to_party_chat(ability_en, weakness_description)
  local buffer = string.rep(' ', 25)

  local party_msg = nil
  if (weakness_description == nil) then
    party_msg = '/p >>>' .. buffer .. ability_en .. buffer .. '<<<'
  else
    party_msg = '/p >>>'.. buffer .. ability_en .. ':  ' .. weakness_description .. buffer .. '<<<'
  end

  windower.chat.input(party_msg)
end


--[[
  Shows an example text box with your settings showing:
  "Hello World" with world being in a random colour
]]
function show_test_text()
  local colour = aa.objects.get_random_colour()
  local test_text = 'Hello ' .. apply_text_colour('World', colour)
  aa_ui_display(test_text)
end


--[[
  If turned on in settings.xml, sents a command through Windower
  to update the state.SortieWeakness list to be the given element
]]
function send_element_weakness_to_gearswap(element_weakness)
  --  If update_gearswap is set and true, import GearSwap and send the command
  if settings.update_gearswap and element_weakness ~= nil and element_weakness ~= '' then
    windower.send_command(
      'gs c set SortieWeakness ' .. element_weakness
    )
  end
end


--[[
  Reads on/off/true/false. No argument flips the current value. Anything else returns nil
]]
function parse_toggle(arg, current)
  if arg == nil then return not current end
  arg = arg:lower()
  if arg == 'on' or arg == 'true' then return true end
  if arg == 'off' or arg == 'false' then return false end
  return nil
end


--[[
  Updates a setting from an in-game command and saves it to settings.xml
]]
function update_setting(command, args)
  local toggles = {
    auto_centre = {settings,      'auto_centre'},
    party       = {settings,      'display_in_chat'},
  }
  local colour_modes = S{'static', 'random', 'white'}

  if command == 'pos' then
    local axis, value = args[1] and args[1]:lower(), tonumber(args[2])
    if (axis ~= 'x' and axis ~= 'y') or not value then
      print('Usage: aa pos x <number> | aa pos y <number>')
      return
    end
    settings.pos[axis] = value
    ui_config.pos[axis] = value
    if axis == 'x' then
      base_x_pos = value
      if settings.auto_centre then print('Note: x is ignored while auto_centre is on ("aa ac off")') end
    end
    print('AitaAxed: pos ' .. axis .. ' = ' .. value)

  elseif command == 'duration' then
    local value = tonumber(args[1])
    if not value or value < 0 then
      print('Usage: aa duration <seconds>  (0 = stay until the next ability)')
      return
    end
    settings.duration = value
    print('AitaAxed: duration = ' .. value)

  elseif command == 'colour' then
    local value = args[1] and args[1]:lower()
    if not colour_modes:contains(value) then
      print('Usage: aa colour static|random|white  (now: ' .. settings.font.colour_mode .. ')')
      return
    end
    settings.font.colour_mode = value
    print('AitaAxed: colour = ' .. value)

  elseif toggles[command] then
    local target, key = toggles[command][1], toggles[command][2]
    local value = parse_toggle(args[1], target[key])
    if value == nil then
      print('Usage: aa ' .. command .. ' [on|off]')
      return
    end
    target[key] = value
    print('AitaAxed: ' .. command .. ' = ' .. (value and 'on' or 'off'))
  end

  config.save(settings)

  if command == 'pos' or command == 'auto_centre' then
    show_test_text()  -- preview the new position
  end
end


--[[
  The equivalent to main(), just don't make it call itself
  It's not supposed to be recursive
]]
function aita_axed(actor_name, ability_en)
  -- Get the text to display and weakness element
  local text_to_display = ''
  local display_weaknesses = nil --  For Party Chat

  if standard_ability_map[actor_name] and standard_ability_map[actor_name][ability_en] then
    text_to_display = format_text_standard(actor_name, ability_en)

  elseif double_weakness_map[actor_name] and double_weakness_map[actor_name][ability_en] then
    text_to_display = format_text_aita(actor_name, ability_en)
    local weakness_info = double_weakness_map[actor_name][ability_en]
    display_weaknesses = weakness_info['element'] .. ' / ' .. weakness_info['skillchain']

    send_element_weakness_to_gearswap(weakness_info['element'])

  elseif gartell_map[actor_name] and gartell_map[actor_name][ability_en] then
    text_to_display = format_text_gartell(actor_name, ability_en)
    local element_weakness = gartell_map[actor_name][ability_en]
    display_weaknesses = element_weakness:upper() .. ' Hands' --  For Party Chat

    send_element_weakness_to_gearswap(element_weakness)

  else
    return  -- not a tracked mob/ability
  end

  --  Ouputs
  if (settings.display_in_chat) then
    output_to_party_chat(ability_en, display_weaknesses)
  end
  aa_ui_display(text_to_display)
end


--[[
  Windower Registered Events
  - action: for the main trigger
  - prerender: for the timer
  - addon command: for custom commands
]]
windower.register_event('action', function (act)
  -- info here: http://dev.windower.net/doku.php?id=lua:api:events:action
  if act.category ~= 7 then return end  -- 7 = TP move readied; skip everything else cheaply

  local actor = windower.ffxi.get_mob_by_id(act.actor_id)
  if actor and actor.is_npc then
    local ability = res.monster_abilities[act.targets[1].actions[1].param]
    if ability and ability.en then
      aita_axed(actor.name, ability.en)
    end
  end
end)


--[[
  Used for timing out and hiding UI
]]
windower.register_event('prerender', function()
  --  Handle time out of UI
  if settings.duration ~= 0 and ui_info_shown and ui_display_start then
    if os.clock() - ui_display_start > settings.duration then
      ui_info_box:hide()
      ui_info_shown = false
      ui_display_start = nil
    end
  end
end)


--[[
  Handle in-game console commands via AitaAxed or aa
]]
windower.register_event('addon command', function (...)
  local splitup = {...}
  if not splitup[1] then return end -- handles //aa

  for i, v in pairs(splitup) do splitup[i] = windower.from_shift_jis(windower.convert_auto_trans(v)) end

  local cmd = table.remove(splitup,1):lower()
  local cmd_args = splitup  -- already converted, command removed

  if cmd == 'help' or cmd == 'h' then
    --  HELP
    local help_with = cmd_args[1]
    if help_with then
      --  Specific function
      print(aa.help.get_help_for(help_with))
    else
      --  Everything
      print(aa.help.show_available_commands())
    end
  elseif aa.help.contains_update_function(cmd) then
    --  Functions with updates
    update_setting(aa.help.get_data_for_command_or_alias(cmd).command, cmd_args)
  elseif cmd == 'reload' or cmd == 'r' then
    --  Reload AitaAxed
    windower.send_command('lua r aitaaxed')
  elseif cmd == 'unload' or cmd == 'u' then
    --  Unload AitaAxed
    windower.send_command('lua u aitaaxed')
  elseif cmd == 'clear' or cmd == 'c' then
    --  Clear dialogue box
    print("Clearing dialogue box")
    aa_ui_hide()
  elseif cmd == 'test' then
    --  Show test text for positioning
    show_test_text()
  elseif cmd == 'config' then
    local pos_x, pos_y = ui_info_box:pos()
    print(pos_x)
    print(pos_y)
  end
end)

