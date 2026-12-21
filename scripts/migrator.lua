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
aa.migrator = aa.migrator or {}

local res = require('resources')

--[[
  One-time upgrade of a 0.4/0.5 settings.xml (detected by <use_colours>).
  Must run before config.load. Edited as text so character sections and comments
  survive: config.save to <global> would delete every character section.
]]
aa.migrator.migrate_settings = function()
  local path = windower.addon_path .. 'data/settings.xml'
  local f = io.open(path, 'r')
  if not f then return end
  local old = f:read('*a')
  f:close()
  if not old:find('<use_colours>') then return end

  local xml = old:gsub('<use_colours>%s*false%s*</use_colours>', '<colour_mode>white</colour_mode>')
                 :gsub('<use_colours>%s*true%s*</use_colours>', '<colour_mode>static</colour_mode>')
                 :gsub('<display_in_chat>%s*false%s*</display_in_chat>', '<display_in_chat>true</display_in_chat>')
                 :gsub('%s*<!%-%- Job specific settings as overrides %-%->', '')
  --  0.6 has no job sections (e.g. <whm>), remove them
  for _, job in pairs(res.jobs) do
    local tag = job.ens:lower()
    xml = xml:gsub('%s*<' .. tag .. '>.-</' .. tag .. '>', '')
  end

  --  Keep the original in case the conversion gets something wrong
  local backup = io.open(windower.addon_path .. 'data/settings_0.5_backup.xml', 'w')
  if not backup then return end  -- no backup, no rewrite
  backup:write(old)
  backup:close()

  f = io.open(path, 'w')
  if not f then return end
  f:write(xml)
  f:close()

  print('AitaAxed: settings.xml upgraded to 0.6 (old copy: data/settings_0.5_backup.xml). Party chat is now on: "aa party off" to turn it off.')
end
