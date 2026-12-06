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

aa = aa or {}
aa.objects = aa.objects or {}

local STONE = 'Stone'
local WATER = 'Water'
local AERO = 'Aero'
local FIRE = 'Fire'
local BLIZZARD = 'Blizzard'
local THUNDER = 'Thunder'
local LIGHT = 'Light'
local DARK = 'Dark'

local RANDOM = 'Random'

local colours = {
  STONE,
  WATER,
  AERO,
  FIRE,
  BLIZZARD,
  THUNDER,
  LIGHT,
}

--  Flat on purpose: config.load stores these under <global> in settings.xml
local defaults = {
  auto_centre = true,
  display_in_chat = true,
  duration = 8,
  show_ability_name = false,
  background = {
    opacity = 75,
  },
  font = {
    size = 50,
    colour_mode = 'static',  -- static | random | white
  },
  padding = 25,
  pos = {
    x = 700,
    y = 100,
  },
  update_gearswap = false,
}

--  Fixed look only. Size, opacity, padding and position come from settings via get_ui_config
local ui_config = {
  bg = {},
  flags = {},
  pos = {},
  text = {
    font = 'Consolas',    --  Mono-spaced font looks much nicer
    fonts = {  -- fallbacks; must be lowercase, texts.lua reads text.fonts
      'Consolas',
      'Lucida Console',
    },
    stroke = {
      width = 2,
      alpha = 255
    },
  },
}

--  Aminon
local ability_weaknesses_aminon = {
  ['Frozen Blood']        = {['element'] = FIRE,      ['skillchain'] = LIGHT},
  ['Demonfire']           = {['element'] = WATER,     ['skillchain'] = DARK},
  ['Torrential Pain']     = {['element'] = THUNDER,   ['skillchain'] = LIGHT},
  ['Ceaseless Surge']     = {['element'] = STONE,     ['skillchain'] = DARK},
  ['Ensepulcher']         = {['element'] = AERO,      ['skillchain'] = LIGHT},
  ['Blast of Reticence']  = {['element'] = BLIZZARD,  ['skillchain'] = DARK},
}

--  Degei & Aita
local ability_weaknesses_aita = {
  ['Icy Grasp']       = {['element'] = FIRE,    ['skillchain'] = LIGHT},
  ['Flaming Kick']    = {['element'] = WATER,   ['skillchain'] = DARK},
  ['Flashflood']      = {['element'] = THUNDER, ['skillchain'] = LIGHT},
  ['Fulminous Smash'] = {['element'] = STONE,   ['skillchain'] = DARK},
  ['Eroding Flesh']   = {['element'] = AERO,    ['skillchain'] = LIGHT},
}

--  Testing (uncomment along with 'Apex Eruca' in double_weakness_map)
-- local ability_testing = {
--   ['Sticky Thread'] = {['element'] = AERO,    ['skillchain'] = LIGHT},
--   ['Incinerate'] = {['element'] = FIRE,      ['skillchain'] = LIGHT},
--   ['Cocoon'] = {['element'] = STONE,     ['skillchain'] = DARK},
-- }

--  Leshonn & Gartell
local ability_weaknesses_gartell = {
  ['Undulating Shockwave'] = AERO,    -- Changes to Wind hands after this move
  ['Shrieking Gale']       = THUNDER, -- Changes to Thunder hands after this move

  -- ['Cocoon'] = AERO,
  -- ['Incinerate'] = FIRE,
  -- ['Sticky Thread'] = STONE,

}

--  Standard Outputs for "enemy_name: abiity_name"
--  Here the element is used to define the text colour
local ability_notification_standard = {
  ['Esurient Botulus'] = {['Slimy Proposal'] = AERO,},

  --  Example and testing fodder: Mr. Apex Eft
  -- ['Apex Eft'] = {
  --   ['Geist Wall']    = AERO,
  --   ['Nimble Snap']   = THUNDER,
  --   ['Numbing Noise'] = AERO,
  --   ['Toxic Spit']    = THUNDER,
  --   ['Cyclotail']     = AERO,},

  -- ['Apex Eruca'] = {
  --   ['Cocoon'] = RANDOM,
  --   ['Incinerate'] = RANDOM,
  --   ['Sticky Thread'] = RANDOM,
  -- },
}

--  double_weakness_map
local double_weakness_map = {
  ['Degei']    = ability_weaknesses_aita,
  ['Aita']     = ability_weaknesses_aita,
  ['Aminon']   = ability_weaknesses_aminon,

  -- ['Apex Eruca'] = ability_testing,
}

local gartell_map = {
  ['Leshonn']  = ability_weaknesses_gartell,
  ['Gartell']  = ability_weaknesses_gartell,

  -- ['Apex Eruca'] = ability_weaknesses_gartell,
}

local element_colour_map = {
  [STONE]    = '(255,255,  0)',   --  Yellow
  [WATER]    = '(  0,  0,255)',   --  Blue
  [AERO]     = '(  0,255,128)',   --  Green
  [FIRE]     = '(255,  0,  0)',   --  Red
  [BLIZZARD] = '(  0,255,255)',   --  Lighter blue
  [THUNDER]  = '(255, 85,230)',   --  Purple/magenta
  [LIGHT]    = '(255,255,255)',   --  White
  [DARK]     = '(255,255,255)',   --  White
}

aa.objects.get_element_colour_map = function()
  return element_colour_map
end


aa.objects.get_settings_defaults = function()
  return defaults
end


--  Copies the user's look settings into ui_config. No nil checks: defaults guarantee every value
aa.objects.get_ui_config = function(settings)
  ui_config.padding   = settings.padding
  ui_config.bg.alpha  = settings.background.opacity
  ui_config.pos.x     = settings.pos.x
  ui_config.pos.y     = settings.pos.y
  ui_config.text.size = settings.font.size

  return ui_config
end


aa.objects.get_standard_ability_map = function()
  return ability_notification_standard
end


aa.objects.get_double_weakness_map = function()
  return double_weakness_map
end


aa.objects.get_gartell_map = function()
  return gartell_map
end


--  Optional exclude: a colour that must not be picked (e.g. the previous one)
aa.objects.get_random_colour = function(exclude)
  local colour
  repeat
    colour = colours[math.random(1, #colours)]
  until colour ~= exclude

  return colour
end


aa.objects.get_random_str_value = function()
  return RANDOM
end
