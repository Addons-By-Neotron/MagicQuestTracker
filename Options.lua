--[[
**********************************************************************
MagicQuestTracker - Configuration options.
**********************************************************************
Copyright (C) 2026 NeoTron

This file is part of MagicQuestTracker, a World of Warcraft Addon

MagicQuestTracker is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

MagicQuestTracker is distributed in the hope that it will be useful, but
WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
General Public License for more details.

You should have received a copy of the GNU General Public License
along with MagicQuestTracker.  If not, see <https://www.gnu.org/licenses/>.

**********************************************************************
]]
local L = LibStub("AceLocale-3.0"):GetLocale("MagicQuestTracker")
local mod = LibStub("AceAddon-3.0"):GetAddon("MagicQuestTracker")
local AceConfigDialog = LibStub("AceConfigDialog-3.0")
local AceConfigRegistry = LibStub("AceConfigRegistry-3.0")
local AceConfig = LibStub("AceConfig-3.0")

local APP_NAME = "Magic Quest Tracker"

-- Control width (x 170px): two columns in the settings panel.
local COLUMN_WIDTH = 1.6
-- Narrower dropdowns, so the three sort/section choices share a row.
local DROPDOWN_WIDTH = 1.0

local options

local function Get(info)
   return mod.db.profile[info[#info]]
end

-- Option setters: refresh data (filters/sorting) or just layout.
local function SetAndUpdate(info, val)
   mod.db.profile[info[#info]] = val
   mod:RequestUpdate()
end

local SORT_VALUES = {
   level = L["Level"],
   name = L["Name"],
   distance = L["Distance"],
}

local function SetAndUpdateDistance(info, val)
   mod.db.profile[info[#info]] = val
   mod:UpdateDistanceTimer()
   mod:RequestUpdate()
end

local OUTLINE_VALUES = {
   [""] = L["None"],
   OUTLINE = L["Outline"],
   THICKOUTLINE = L["Thick outline"],
}

local function FontGroup(role, name, order)
   return {
      type = "group",
      name = name,
      inline = true,
      order = order,
      get = function(info) return mod:GetDisplayTheme().fonts[role][info[#info]] end,
      set = function(info, val)
         mod:GetDisplayTheme().fonts[role][info[#info]] = val
         mod:ApplyLayout()
      end,
      args = {
         face = {
            type = "select",
            dialogControl = "LSM30_Font",
            name = L["Font"],
            values = AceGUIWidgetLSMlists.font,
            order = 1,
         },
         size = {
            type = "range",
            name = L["Font size"],
            min = 6, max = 30, step = 1,
            order = 2,
         },
         outline = {
            type = "select",
            name = L["Outline"],
            values = OUTLINE_VALUES,
            order = 3,
         },
      },
   }
end

local function IsNotCustom()
   return not mod:GetCustomTheme()
end

-- Color with opacity in the selected custom theme.
local function ColorOption(name, order)
   return {
      type = "color",
      name = name,
      hasAlpha = true,
      order = order,
      get = function(info)
         local c = mod:GetDisplayTheme()[info[#info - 1]][info[#info]]
         return c.r, c.g, c.b, c.a
      end,
      set = function(info, r, g, b, a)
         local c = mod:GetDisplayTheme()[info[#info - 1]][info[#info]]
         c.r, c.g, c.b, c.a = r, g, b, a
         mod:ApplyLayout()
      end,
   }
end

-- Bar texture, color and border for one header kind of the selected custom theme.
local function CustomGroup(kind, name, order, desc)
   return {
      type = "group",
      name = name,
      inline = true,
      order = order,
      get = function(info) return mod:GetDisplayTheme()[kind][info[#info]] end,
      set = function(info, val)
         mod:GetDisplayTheme()[kind][info[#info]] = val
         mod:ApplyLayout()
      end,
      args = {
         desc = desc and { type = "description", name = desc, order = 0 } or nil,
         borderedButton = kind == "title" and {
            type = "toggle",
            name = L["Bordered minimize button"],
            order = 6,
         } or nil,
         texture = {
            type = "select",
            dialogControl = "LSM30_Statusbar",
            name = L["Bar texture"],
            values = function() return mod:GetBarTextureList() end,
            order = 1,
         },
         color = ColorOption(L["Bar color"], 2),
         border = {
            type = "select",
            dialogControl = "LSM30_Border",
            name = L["Border"],
            values = AceGUIWidgetLSMlists.border,
            order = 3,
         },
         borderSize = {
            type = "range",
            name = L["Border size"],
            min = 1, max = 32, step = 1,
            order = 4,
         },
         borderColor = ColorOption(L["Border color"], 5),
      },
   }
end

-- Tracker background tab of the selected custom theme.
local function BackgroundGroup(order)
   local function Settings() return mod:GetDisplayTheme().background end
   local function RGBOption(name, order, desc)
      return {
         type = "color",
         name = name,
         desc = desc,
         order = order,
         get = function(info)
            local c = Settings()[info[#info]]
            return c.r, c.g, c.b
         end,
         set = function(info, r, g, b)
            local c = Settings()[info[#info]]
            c.r, c.g, c.b = r, g, b
            mod:ApplyLayout()
         end,
      }
   end
   return {
      type = "group",
      name = L["Background"],
      order = order,
      get = function(info) return Settings()[info[#info]] end,
      set = function(info, val)
         Settings()[info[#info]] = val
         mod:ApplyLayout()
      end,
      args = {
         texture = {
            type = "select",
            dialogControl = "LSM30_Background",
            name = L["Background texture"],
            values = AceGUIWidgetLSMlists.background,
            order = 1,
         },
         color = RGBOption(L["Background color"], 2),
         alpha = {
            type = "range",
            name = L["Background opacity"],
            desc = L["Background opacity when the mouse is not over the tracker."],
            min = 0, max = 1, step = 0.01, bigStep = 0.05, isPercent = true,
            order = 3,
         },
         hoverAlpha = {
            type = "range",
            name = L["Mouseover opacity"],
            desc = L["Background opacity when the mouse is over the tracker."],
            min = 0, max = 1, step = 0.01, bigStep = 0.05, isPercent = true,
            order = 4,
         },
         border = {
            type = "select",
            dialogControl = "LSM30_Border",
            name = L["Border"],
            values = AceGUIWidgetLSMlists.border,
            order = 5,
         },
         borderSize = {
            type = "range",
            name = L["Border size"],
            min = 1, max = 32, step = 1,
            order = 6,
         },
         borderColor = RGBOption(L["Border color"], 7),
         borderFade = {
            type = "toggle",
            name = L["Border follows background opacity"],
            desc = L["Fade the border in and out with the background. Turn off to give the border its own opacity."],
            get = function() return Settings().borderFade ~= false end,
            order = 8,
            width = "full",
         },
         borderAlpha = {
            type = "range",
            name = L["Border opacity"],
            min = 0, max = 1, step = 0.01, bigStep = 0.05, isPercent = true,
            get = function() return Settings().borderAlpha or 1 end,
            disabled = function() return Settings().borderFade ~= false end,
            order = 9,
         },
      },
   }
end

-- Text color of the selected custom theme (theme.colors[key]).
local function TextColor(name, order, desc)
   return {
      type = "color",
      name = name,
      desc = desc,
      order = order,
      get = function(info)
         local c = mod:GetDisplayTheme().colors[info[#info]]
         return c.r, c.g, c.b
      end,
      set = function(info, r, g, b)
         local c = mod:GetDisplayTheme().colors[info[#info]]
         c.r, c.g, c.b = r, g, b
         mod:ApplyLayout()
      end,
   }
end

local function ColorGroup(name, order, args)
   return { type = "group", name = name, inline = true, order = order, args = args }
end

local METERS_PER_YARD = 0.9144

--- An item's name in the game's language, or `fallback` until it's cached
--- (asks the game to load it).
local function ItemName(itemID, fallback)
   local name = C_Item.GetItemNameByID(itemID)
   if not name and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
   return name or fallback
end

local function UsesMeters()
   local units = mod.db.profile.distanceUnits
   return units == "meters" or units == "metric"
end

local function DisableForBuiltIn(group)
   for _, option in pairs(group.args) do
      if option.type == "group" then
         DisableForBuiltIn(option)
      elseif option.type ~= "description" and option.type ~= "header" then
         option.disabled = IsNotCustom
      end
   end
end

-- Fold icon selection for zone and section headers (profile.zoneFold, ...).
local function FoldStyleOption(name, key, order)
   return {
      type = "select",
      name = name,
      desc = L["The icon that shows whether a header is folded. Colored like the header text, except for the Blizzard style."],
      values = {
         none = L["None"],
         blizzard = L["Blizzard"],
         triangle = L["Triangle"],
         chevron = L["Chevron"],
         box = L["Plus / minus box"],
         plusminus = L["Plus / minus"],
      },
      sorting = { "none", "blizzard", "triangle", "chevron", "box", "plusminus" },
      order = order,
      width = DROPDOWN_WIDTH,
      get = function() return mod.db.profile[key] end,
      set = function(_, val)
         mod.db.profile[key] = val
         mod:RequestUpdate()
      end,
   }
end

local function FoldPositionOption(name, key, order, styleKey)
   return {
      type = "select",
      name = name,
      values = { left = L["Left"], after = L["Right of title"], right = L["Right"] },
      sorting = { "left", "after", "right" },
      order = order,
      width = DROPDOWN_WIDTH,
      disabled = function() return mod.db.profile[styleKey] == "none" or (styleKey == "zoneFold" and mod:GetZoneHeaderMode() == "always") end,
      get = function() return mod.db.profile[key] end,
      set = function(_, val)
         mod.db.profile[key] = val
         mod:RequestUpdate()
      end,
   }
end

local function BuildOptions()
   options = {
      general = {
         type = "group",
         name = APP_NAME,
         get = Get,
         set = SetAndUpdate,
         childGroups = "tab",
         args = {
            desc = {
               type = "description",
               name = L["A quest tracker that groups quests by zone, sorts them by level and shows tracked recipes in a separate section."],
               order = 0,
               fontSize = "medium",
            },
            wizard = {
               type = "execute",
               name = L["Run setup wizard"],
               desc = L["Pick Blizzard's look or one of the themes, then choose the features. Changes apply right away; cancel to put everything back."],
               order = 1,
               width = COLUMN_WIDTH,
               func = function()
                  -- The settings would cover the tracker the wizard previews.
                  if InCombatLockdown() then return mod:ShowWizard() end
                  mod:CloseConfig()
                  mod:ShowWizard()
               end,
            },
            view = {
               type = "select",
               name = L["Quests shown"],
               desc = L["All quests in the quest log, only those in your current zone, or only the quests you track (the built-in watch list). The current zone also includes quests with objectives shown on its map, which can reach into a neighboring zone. Middle-click the tracker title to cycle through them."],
               values = {
                  all = L["All quests"],
                  zone = L["Current zone only"],
                  tracked = L["Tracked quests only"],
               },
               sorting = { "all", "zone", "tracked" },
               order = 2,
               width = DROPDOWN_WIDTH,
               get = function() return mod:GetView() end,
               set = function(_, val) mod:SetView(val) end,
            },
            quests = {
               type = "group",
               name = L["Quests"],
               order = 10,
               args = {
                  autoTrack = {
                     type = "toggle",
                     name = L["Automatically track new quests"],
                     desc = L["Add quests to the watch list when you accept them. This is the game's own automatic quest tracking setting."],
                     order = 1,
                     width = COLUMN_WIDTH,
                     get = function() return GetCVarBool("autoQuestWatch") end,
                     set = function(_, val) (C_CVar and C_CVar.SetCVar or SetCVar)("autoQuestWatch", val and "1" or "0") end,
                  },
                  currentZoneFirst = {
                     type = "toggle",
                     name = L["Show current zone first"],
                     desc = L["Place the zone you are currently in at the top. Remaining zones are sorted using the zone sort order."],
                     order = 2,
                     width = COLUMN_WIDTH,
                  },
                  autoFoldZones = {
                     type = "toggle",
                     name = L["Auto-fold other zones"],
                     desc = L["When showing all quests, fold every zone except the current one whenever you enter a new zone. Zones you unfold stay open until the next zone change."],
                     order = 3,
                     width = COLUMN_WIDTH,
                     disabled = function() return mod:GetView() == "zone" or mod:GetZoneHeaderMode() == "always" end,
                     set = function(_, val)
                        mod.db.profile.autoFoldZones = val
                        mod.db.char.autoFoldZone = nil  -- apply right away
                        mod:RequestUpdate()
                     end,
                  },
                  hideRedQuests = {
                     type = "toggle",
                     name = L["Hide red quests"],
                     desc = L["Hide quests that are too difficult for your level. The focused quest is always shown. Also in the right-click menu of the title and the Quests header."],
                     order = 3.1,
                     width = COLUMN_WIDTH,
                  },
                  hideGrayQuests = {
                     type = "toggle",
                     name = L["Hide gray quests"],
                     desc = L["Hide quests that are too easy to give much experience. The focused quest is always shown. Also in the right-click menu of the title and the Quests header."],
                     order = 3.2,
                     width = COLUMN_WIDTH,
                  },
                  kerzoQuestLog = {
                     type = "toggle",
                     name = L["Open quests in Kerzo Classic Quest Log"],
                     desc = L["Left-clicking a quest opens it in Kerzo Classic Quest Log instead of the quest details window. The right-click menu still opens the details window."],
                     order = 3.3,
                     width = COLUMN_WIDTH,
                     hidden = function() return not mod:HasKerzoQuestLog() end,
                  },
                  mapQuestClicks = {
                     type = "toggle",
                     name = L["Left-click opens the map"],
                     desc = L["Left-clicking a quest opens it on Blizzard's map instead of the quest details window, like the built-in tracker. Opening the map from an addon breaks parts of it in combat until you reload. In combat a click still opens the details window."],
                     order = 3.4,
                     width = COLUMN_WIDTH,
                     disabled = function() return mod:UseKerzoQuestLog() end,
                     set = function(_, val)
                        if not val then
                           mod.db.profile.mapQuestClicks = false
                           return
                        end
                        mod:ShowConfirmDialog({
                           text = L["Opening the map from an addon taints Blizzard's map. Until you reload, the map and the quest log can stop working in combat and show \"action blocked\" errors, which other addons or Blizzard may get the blame for. Only turn this on if you would rather have the map than avoid those errors."],
                           checkboxText = L["I understand this will break things in combat"],
                           requireCheckbox = true,
                           acceptText = L["Turn on"],
                           onAccept = function(checked)
                              if not checked then return end
                              mod.db.profile.mapQuestClicks = true
                              mod:NotifyOptionsChanged()
                           end,
                        })
                     end,
                  },
                  zoneSort = {
                     type = "select",
                     name = L["Zone sort order"],
                     desc = L["How zones are ordered. Level sorts zones by their lowest level quest, distance by their nearest quest."],
                     values = SORT_VALUES,
                     order = 4,
                     width = DROPDOWN_WIDTH,
                     set = SetAndUpdateDistance,
                  },
                  questSort = {
                     type = "select",
                     name = L["Quest sort order"],
                     desc = L["How quests are ordered within each zone. Distance sorts by straight-line distance to the quest's next location on the map; quests without one are listed last."],
                     values = SORT_VALUES,
                     order = 5,
                     width = DROPDOWN_WIDTH,
                     set = SetAndUpdateDistance,
                  },
                  headers = {
                     type = "group",
                     name = L["Headers"],
                     inline = true,
                     order = 6,
                     args = {
                        hideZoneHeaders = {
                           type = "select",
                           name = L["Zone headers"],
                           desc = L["Show or hide the zone headers. Without them the quests of all zones are listed together. This also affects the headers of the Completed and Focused / Tracked sections."],
                           values = {
                              never = L["Show"],
                              single = L["Hide when only one is shown"],
                              always = L["Hide"],
                           },
                           sorting = { "never", "single", "always" },
                           order = 1,
                           width = DROPDOWN_WIDTH,
                           get = function() return mod:GetZoneHeaderMode() end,
                           set = function(_, val) mod:SetZoneHeaderMode(val) end,
                        },
                        simpleZoneHeaders = {
                           type = "toggle",
                           name = L["Simple zone headers"],
                           desc = L["Leave the quest and completed counts out of zone headers."],
                           order = 7,
                           width = COLUMN_WIDTH,
                           disabled = function() return mod:GetZoneHeaderMode() == "always" end,
                        },
                        sectionCounts = {
                           type = "select",
                           name = L["Section header counts"],
                           desc = L["What section headers like Quests and World Quests show after the name: the number of quests and, for Quests, the most you can have; only the number; or nothing."],
                           values = {
                              full = L["Count and maximum"],
                              count = L["Count only"],
                              none = L["None"],
                           },
                           sorting = { "full", "count", "none" },
                           order = 3.7,
                           width = DROPDOWN_WIDTH,
                           get = function() return mod:GetSectionCountMode() end,
                           set = function(_, val) mod:SetSectionCountMode(val) end,
                        },
                        -- Rows: zone dropdowns, section dropdowns, then the toggles.
                        zoneFold = FoldStyleOption(L["Zone fold icon"], "zoneFold", 2),
                        zoneFoldPosition = FoldPositionOption(L["Zone fold icon position"], "zoneFoldPosition", 3, "zoneFold"),
                        sectionBreak = { type = "description", name = "", order = 3.5, width = "full" },
                        sectionFold = FoldStyleOption(L["Section fold icon"], "sectionFold", 4),
                        sectionFoldPosition = FoldPositionOption(L["Section fold icon position"], "sectionFoldPosition", 5, "sectionFold"),
                        toggleBreak = { type = "description", name = "", order = 6, width = "full" },
                     },
                  },
               },
            },
            sections = {
               type = "group",
               name = L["Sections"],
               order = 20,
               args = {
                  focusedSection = {
                     type = "select",
                     name = L["Section on top"],
                     desc = L["Show a section above the zones: Focused holds the focused quest, Tracked also holds the quests on the built-in watch list. Those quests move out of their zones, and the focused quest is shown even when other settings would hide it. When only watched quests are shown, Tracked holds just the focused quest."],
                     values = {
                        none = L["None"],
                        focused = L["Focused"],
                        tracked = L["Tracked"],
                     },
                     sorting = { "none", "focused", "tracked" },
                     order = 1,
                     width = DROPDOWN_WIDTH,
                  },
                  focusedPosition = {
                     type = "select",
                     name = L["Section on top position"],
                     desc = L["Where the Focused / Tracked section goes: above or below the zones."],
                     values = { top = L["Above the zones"], bottom = L["Below the zones"] },
                     sorting = { "top", "bottom" },
                     order = 2,
                     width = DROPDOWN_WIDTH,
                     disabled = function() return mod.db.profile.focusedSection == "none" end,
                  },
                  timedSection = {
                     type = "toggle",
                     name = L["Timed section"],
                     desc = L["Show quests with a time limit in their own section on top, least time left first. They are shown whatever the filters."],
                     order = 2.5,
                     width = "full",
                  },
                  completedSection = {
                     type = "select",
                     name = L["Completed section"],
                     desc = L["Show completed quests in their own section below the section on top: all of them, or only those in the current zone and its sub-areas. Zone headers show how many of their quests are complete."],
                     values = {
                        none = L["Disabled"],
                        all = L["All"],
                        current = L["Current zone"],
                     },
                     sorting = { "none", "all", "current" },
                     order = 3,
                     width = DROPDOWN_WIDTH,
                  },
                  completedPosition = {
                     type = "select",
                     name = L["Completed section position"],
                     desc = L["Where the Completed section goes: above or below the zones (and the Focused / Tracked section)."],
                     values = { top = L["Above the zones"], bottom = L["Below the zones"] },
                     sorting = { "top", "bottom" },
                     order = 4,
                     width = DROPDOWN_WIDTH,
                     get = function()
                        local profile = mod.db.profile
                        return profile.completedPosition or (profile.completedSort == "last" and "bottom" or "top")
                     end,
                     disabled = function() return mod.db.profile.completedSection == "none" end,
                  },
                  completedSort = {
                     type = "select",
                     name = L["Completed quests"],
                     desc = L["Where completed quests go, within each zone or as the Completed section: sorted like the other quests, first or last."],
                     values = {
                        normal = L["Sorted normally"],
                        first = L["First"],
                        last = L["Last"],
                     },
                     sorting = { "normal", "first", "last" },
                     order = 5,
                     width = DROPDOWN_WIDTH,
                  },
                  campaignSection = {
                     type = "toggle",
                     name = L["Campaign section"],
                     desc = L["Show campaign quests in a Campaign section of their own, next to Quests."],
                     order = 5.05,
                     width = COLUMN_WIDTH,
                     hidden = function() return mod.IS_FOREVER or not C_CampaignInfo end,
                  },
                  campaignPosition = {
                     type = "select",
                     name = L["Campaign section position"],
                     desc = L["Where the Campaign section goes: above or below Quests."],
                     values = { top = L["Above the quests"], bottom = L["Below the quests"] },
                     sorting = { "top", "bottom" },
                     order = 5.06,
                     width = DROPDOWN_WIDTH,
                     hidden = function() return mod.IS_FOREVER or not C_CampaignInfo end,
                     disabled = function() return not mod.db.profile.campaignSection end,
                  },
                  travelSection = {
                     type = "toggle",
                     name = L["Travel section"],
                     desc = L["Show quests that were complete as soon as you accepted them, with nothing to do but talk to someone, in their own section. They are kept apart from the quests you completed yourself."],
                     order = 5.1,
                     width = COLUMN_WIDTH,
                  },
                  travelPosition = {
                     type = "select",
                     name = L["Travel section position"],
                     desc = L["Where the Travel section goes: above or below the zones (and the Completed section)."],
                     values = { top = L["Above the zones"], bottom = L["Below the zones"] },
                     sorting = { "top", "bottom" },
                     order = 5.2,
                     width = DROPDOWN_WIDTH,
                     disabled = function() return not mod.db.profile.travelSection end,
                  },
                  separateSections = {
                     type = "toggle",
                     name = L["Completed and Travel as own sections"],
                     desc = L["Show the Completed and Travel sections next to Quests instead of inside it, with their quests grouped by zone again. Their position settings put them above or below Quests."],
                     order = 5.3,
                     width = "full",
                     disabled = function()
                        local profile = mod.db.profile
                        return profile.completedSection == "none" and not profile.travelSection
                     end,
                  },
                  showRecipes = {
                     type = "toggle",
                     name = L["Show tracked recipes"],
                     desc = L["Show recipes tracked from the professions window in a separate section."],
                     order = 6,
                     width = COLUMN_WIDTH,
                  },
                  showAchievements = {
                     type = "toggle",
                     name = L["Show tracked achievements"],
                     desc = L["Show tracked achievements in a separate section."],
                     order = 7,
                     width = COLUMN_WIDTH,
                     hidden = function() return not (C_ContentTracking and GetAchievementInfo) end,
                  },
                  showDungeonBosses = {
                     type = "toggle",
                     name = L["Show dungeon bosses"],
                     desc = L["In dungeons and raids, list the bosses in a Dungeon section and check them off as they are defeated, like Retail does."],
                     order = 7.5,
                     width = COLUMN_WIDTH,
                     hidden = function() return not mod.IS_FOREVER end,
                  },
                  dungeonSummaryOnLeave = {
                     type = "toggle",
                     name = L["Print run summary on leaving"],
                     desc = L["Print the dungeon run's kills and stats to the chat frame when leaving the dungeon. Right-click the Dungeon header to print it any time."],
                     order = 7.7,
                     width = COLUMN_WIDTH,
                     hidden = function() return not mod.IS_FOREVER end,
                  },
                  dungeonStats = {
                     type = "group",
                     name = L["Dungeon run stats"],
                     inline = true,
                     order = 20,
                     hidden = function() return not mod.IS_FOREVER end,
                     args = {
                        showDungeonStats = {
                           type = "toggle",
                           name = L["Show run stats"],
                           desc = L["In dungeons and raids, show what the current run has given so far in the Dungeon section: XP, money, deaths and time."],
                           order = 1,
                           width = "full",
                           disabled = function() return not mod.db.profile.showDungeonBosses end,
                        },
                        dungeonStatsXP = {
                           type = "toggle",
                           name = L["XP"],
                           desc = L["XP gained inside the dungeon."],
                           order = 2,
                           width = COLUMN_WIDTH,
                           disabled = function() return not (mod.db.profile.showDungeonBosses and mod.db.profile.showDungeonStats) end,
                        },
                        dungeonStatsQuestXP = {
                           type = "toggle",
                           name = L["Quest XP"],
                           desc = L["XP rewards of this dungeon's quests completed during the run, counted when complete."],
                           order = 3,
                           width = COLUMN_WIDTH,
                           disabled = function() return not (mod.db.profile.showDungeonBosses and mod.db.profile.showDungeonStats) end,
                        },
                        dungeonStatsMoney = {
                           type = "toggle",
                           name = L["Money"],
                           desc = L["Money looted inside the dungeon, plus what the looted items sell for at a vendor."],
                           order = 4,
                           width = COLUMN_WIDTH,
                           disabled = function() return not (mod.db.profile.showDungeonBosses and mod.db.profile.showDungeonStats) end,
                        },
                        dungeonStatsDeaths = {
                           type = "toggle",
                           name = L["Deaths"],
                           desc = L["How many times you died in the run."],
                           order = 5,
                           width = COLUMN_WIDTH,
                           disabled = function() return not (mod.db.profile.showDungeonBosses and mod.db.profile.showDungeonStats) end,
                        },
                        dungeonStatsTime = {
                           type = "toggle",
                           name = L["Time"],
                           desc = L["Time from the first fight to the last boss."],
                           order = 6,
                           width = COLUMN_WIDTH,
                           disabled = function() return not (mod.db.profile.showDungeonBosses and mod.db.profile.showDungeonStats) end,
                        },
                     },
                  },
                  showWorldQuests = {
                     type = "toggle",
                     name = L["Show world quests"],
                     desc = L["Show world quests in the current area and tracked world quests in a separate section."],
                     order = 8,
                     width = COLUMN_WIDTH,
                     hidden = function() return mod.IS_FOREVER or not GetTasksTable end,
                  },
                  showBonusObjectives = {
                     type = "toggle",
                     name = L["Show bonus objectives"],
                     desc = L["Show bonus objectives in the current area in a separate section."],
                     order = 9,
                     width = COLUMN_WIDTH,
                     hidden = function() return mod.IS_FOREVER or not GetTasksTable end,
                  },
                  worldQuestsPosition = {
                     type = "select",
                     name = L["World Quests position"],
                     desc = L["Where the World Quests section goes: above the quests (and the Timed, Tracked and Focused sections) or below them."],
                     values = { top = L["Above the quests"], bottom = L["Below the quests"] },
                     sorting = { "top", "bottom" },
                     order = 9.5,
                     width = DROPDOWN_WIDTH,
                     hidden = function() return mod.IS_FOREVER or not GetTasksTable end,
                     disabled = function() return not mod.db.profile.showWorldQuests end,
                  },
               },
            },
            titles = {
               type = "group",
               name = L["Quest titles"],
               order = 30,
               args = {
                  showLevel = {
                     type = "toggle",
                     name = L["Show quest level"],
                     desc = L["Prefix quest titles with their level. + marks elite and group quests, D dungeon, R raid and H heroic quests."],
                     order = 1,
                     width = COLUMN_WIDTH,
                  },
                  showQuestTags = {
                     type = "toggle",
                     name = L["Show quest type"],
                     desc = L["Append the quest type, such as Elite, Dungeon, Raid or Daily, to quest titles."],
                     order = 2,
                     width = COLUMN_WIDTH,
                  },
                  colorByDifficulty = {
                     type = "toggle",
                     name = L["Color by difficulty"],
                     desc = L["Color quest titles by their difficulty relative to your level."],
                     order = 3,
                     width = COLUMN_WIDTH,
                  },
                  colorCompleteQuests = {
                     type = "toggle",
                     name = L["Color completed quests"],
                     desc = L["Color the titles of completed quests with the Completed quest color, instead of by difficulty."],
                     order = 4,
                     width = COLUMN_WIDTH,
                  },
                  showCompletedObjectives = {
                     type = "toggle",
                     name = L["Show completed objectives"],
                     desc = L["Show finished objectives of incomplete quests, dimmed."],
                     order = 5,
                     width = COLUMN_WIDTH,
                  },
                  timerBars = {
                     type = "toggle",
                     name = L["Show timer bars"],
                     desc = L["Show time limits as a bar that empties as time runs out, instead of a line of text."],
                     order = 5.5,
                     width = COLUMN_WIDTH,
                  },
                  markWatchedQuests = {
                     type = "toggle",
                     name = L["Mark tracked quests"],
                     desc = L["Show a check mark after quests on the built-in watch list. Not shown in the section on top, or when only watched quests are shown."],
                     order = 6,
                     width = COLUMN_WIDTH,
                     disabled = function() return not mod.db.profile.showAllQuests end,
                  },
                  markForeverQuests = {
                     type = "toggle",
                     name = L["Mark new Forever quests"],
                     desc = L["Show an infinity sign after quests that were not in original Classic."],
                     order = 7,
                     width = COLUMN_WIDTH,
                     hidden = function() return not mod.IS_FOREVER end,
                  },
               },
            },
            navigation = {
               type = "group",
               name = L["Distance and navigation"],
               order = 40,
               args = {
                  blizzardFocus = {
                     type = "toggle",
                     name = L["Use Blizzard quest focus"],
                     desc = L["Let the tracker focus (super track) quests for Blizzard's navigation, and show the quest POI buttons. Focusing quests from an addon can cause harmless errors about blocked or tainted actions in Blizzard's UI; turn this off to avoid them."],
                     order = 1,
                     width = COLUMN_WIDTH,
                  },
                  showPOIButtons = {
                     type = "toggle",
                     name = L["Show quest POI buttons"],
                     desc = L["Show the quest map icon next to each quest, like the built-in tracker. Click it to focus the quest. Follows the game's quest POI setting."],
                     order = 2,
                     width = COLUMN_WIDTH,
                     disabled = function() return not mod.db.profile.blizzardFocus end,
                  },
                  poiTomTom = {
                     type = "toggle",
                     name = L["Quest icon sets TomTom waypoint"],
                     desc = L["Clicking a quest's icon also sets the TomTom waypoint, like ctrl-clicking its title. Unfocusing a quest leaves the waypoint alone."],
                     order = 3,
                     width = COLUMN_WIDTH,
                     hidden = function() return not mod:HasTomTom() end,
                     disabled = function() return not mod.db.profile.blizzardFocus end,
                  },
                  tomtomFollowFocus = {
                     type = "toggle",
                     name = L["TomTom waypoint follows focus"],
                     desc = L["When the focused quest has the TomTom waypoint you set, move the waypoint along as the quest moves on: to the next objective area, then to the turn-in."],
                     order = 3.5,
                     width = COLUMN_WIDTH,
                     hidden = function() return not mod:HasTomTom() end,
                  },
                  waypointMode = {
                     type = "select",
                     name = L["Ctrl-click navigation"],
                     desc = L["What ctrl-clicking a quest does: set a TomTom waypoint, focus the quest for Blizzard's navigation, or both."],
                     values = {
                        tomtom = L["TomTom"],
                        blizzard = L["Blizzard"],
                        both = L["Both"],
                     },
                     order = 4,
                     -- Without TomTom, ctrl-click always uses Blizzard's navigation.
                     hidden = function() return not mod:HasTomTom() end,
                     disabled = function() return not mod.db.profile.blizzardFocus end,
                     width = COLUMN_WIDTH,
                  },
                  showDistance = {
                     type = "toggle",
                     name = L["Show distance"],
                     desc = L["Show the straight-line distance to each quest's next location on the map."],
                     order = 6,
                     width = COLUMN_WIDTH,
                     set = SetAndUpdateDistance,
                  },
                  distanceUnits = {
                     type = "select",
                     name = L["Distance units"],
                     desc = L["Show distances in yards or meters, optionally switching to miles or kilometers for long distances."],
                     values = {
                        yards = L["Yards"],
                        meters = L["Meters"],
                        imperial = L["Yards / miles"],
                        metric = L["Meters / kilometers"],
                     },
                     sorting = { "yards", "imperial", "meters", "metric" },
                     order = 7,
                     width = COLUMN_WIDTH,
                     disabled = function()
                        local profile = mod.db.profile
                        return not (profile.showDistance or profile.showDirection)
                     end,
                  },
                  showDirection = {
                     type = "toggle",
                     name = L["Show direction"],
                     desc = L["Show an arrow pointing toward each quest's next location on the map. Not available in instances."],
                     order = 8,
                     width = COLUMN_WIDTH,
                     set = SetAndUpdateDistance,
                  },
                  arrowSize = {
                     type = "range",
                     name = L["Arrow size"],
                     min = 8, max = 32, step = 1,
                     order = 9,
                     width = COLUMN_WIDTH,
                     disabled = function() return not mod.db.profile.showDirection end,
                  },
                  arrowMaxDistance = {
                     type = "range",
                     -- Saved in yards, shown in the selected distance units.
                     name = function()
                        return format(L["Arrow max distance (%s)"], UsesMeters() and L["m"] or L["yd"])
                     end,
                     desc = L["Only show arrows for quests in other zones within this distance. Quests in the current zone, including those with objectives shown on its map, always get an arrow. 0 shows arrows at any distance."],
                     min = 0, max = 5000, step = 50, bigStep = 250,
                     order = 10,
                     width = COLUMN_WIDTH,
                     disabled = function() return not mod.db.profile.showDirection end,
                     get = function()
                        local yards = mod.db.profile.arrowMaxDistance
                        return UsesMeters() and math.floor(yards * METERS_PER_YARD / 50 + 0.5) * 50 or yards
                     end,
                     set = function(_, val)
                        mod.db.profile.arrowMaxDistance = UsesMeters() and val / METERS_PER_YARD or val
                        mod:RequestUpdate()
                     end,
                  },
               },
            },
            buttons = {
               type = "group",
               name = L["Buttons"],
               order = 50,
               args = {
                  showItemButtons = {
                     type = "toggle",
                     name = L["Show quest item buttons"],
                     desc = L["Show a button to use the quest item next to quests that have one. While a button is shown, the tracker does not update or scroll during combat."],
                     order = 1,
                     width = COLUMN_WIDTH,
                  },
                  showFindGroupButton = {
                     type = "toggle",
                     name = L["Show find group buttons"],
                     desc = L["Show the group finder button on quests that support it, like the built-in tracker."],
                     order = 2,
                     width = COLUMN_WIDTH,
                     hidden = function() return mod.IS_FOREVER end,
                  },
                  showPlayButton = {
                     type = "toggle",
                     name = function()
                        if mod:GetQuestVoice() then return L["Show quest voiceover buttons"] end
                        return L["Show quest voiceover buttons (needs Spoken Quests)"]
                     end,
                     desc = L["Show a play button on quests that have a voiceover, to hear the quest text read aloud. Needs the Spoken Quests addon."],
                     order = 3,
                     width = COLUMN_WIDTH,
                     disabled = function() return not mod:GetQuestVoice() end,
                     hidden = function() return not mod.IS_FOREVER end,
                  },
                  buttonsOnHover = {
                     type = "toggle",
                     name = L["Show buttons on mouseover"],
                     desc = L["Hide the quest markers, find group and voiceover buttons until the mouse is over the tracker, for a cleaner look; the quests move into the space they leave. Quest item buttons stay visible."],
                     order = 4,
                     width = COLUMN_WIDTH,
                  },
                  questBarGroup = {
                     type = "group",
                     name = L["Quest item bar"],
                     inline = true,
                     order = 10,
                     hidden = function() return not GetQuestLogSpecialItemInfo end,
                     set = function(info, val)
                        mod.db.profile[info[#info]] = val
                        mod:ApplyQuestBar()
                     end,
                     disabled = function(info)
                        return info[#info] ~= "questBar" and info[#info] ~= "questBarHelp" and not mod.db.profile.questBar
                     end,
                     args = {
                        questBarHelp = {
                           type = "description",
                           name = L["A separate bar with the items of the quests in your log, with key bindings (Key Bindings, Magic Quest Tracker section). The first button holds the focused quest's item, or else the nearest one; the others follow the quest log order. Move it in Edit Mode."],
                           order = 0,
                        },
                        questBar = {
                           type = "toggle",
                           name = L["Show quest item bar"],
                           order = 1,
                           width = COLUMN_WIDTH,
                        },
                        questBarMaxDistance = {
                           type = "range",
                           -- Saved in yards, shown in the selected distance units.
                           name = function()
                              return format(L["Max distance (%s)"], UsesMeters() and L["m"] or L["yd"])
                           end,
                           desc = L["Only show the items of quests whose objective area is within this distance. The focused quest's item is always shown. 0 shows items at any distance."],
                           min = 0, max = 2000, step = 50, bigStep = 100,
                           order = 1.5,
                           width = COLUMN_WIDTH,
                           get = function()
                              local yards = mod.db.profile.questBarMaxDistance
                              return UsesMeters() and math.floor(yards * METERS_PER_YARD / 50 + 0.5) * 50 or yards
                           end,
                           set = function(_, val)
                              mod.db.profile.questBarMaxDistance = UsesMeters() and val / METERS_PER_YARD or val
                              mod:ApplyQuestBar()
                           end,
                        },
                        questBarVertical = {
                           type = "toggle",
                           name = L["Vertical"],
                           order = 2,
                           width = COLUMN_WIDTH,
                        },
                        questBarAlign = {
                           type = "select",
                           name = L["Alignment"],
                           desc = L["Where the buttons go when there are fewer items than buttons."],
                           values = function() return mod:GetQuestBarAlignLabels() end,
                           sorting = { "start", "center", "end" },
                           order = 2.5,
                           width = DROPDOWN_WIDTH,
                        },
                        questBarBreak = { type = "description", name = "", order = 2.9, width = "full" },
                        questBarButtons = {
                           type = "range",
                           name = L["Buttons"],
                           min = 1, max = mod.QUEST_BAR_MAX_BUTTONS or 5, step = 1,
                           order = 3,
                        },
                        questBarSpacing = {
                           type = "range",
                           name = L["Spacing"],
                           min = 0, max = 20, step = 1,
                           order = 4,
                        },
                        questBarScale = {
                           type = "range",
                           name = L["Scale"],
                           desc = L["Saved per Edit Mode layout, like the position."],
                           min = 0.5, max = 2, step = 0.05, isPercent = true,
                           order = 5,
                           get = function() return mod:GetQuestBarLayout().scale end,
                           set = function(_, val)
                              mod:GetQuestBarLayout().scale = val
                              mod:ApplyQuestBarLayout()
                           end,
                        },
                        questBarReagentItems = {
                           type = "toggle",
                           -- Item names from the game, in its language (English until cached).
                           name = function() return format(L["Show %s"], ItemName(11020, "Evergreen Pouch")) end,
                           desc = function()
                              return format(L["Show %s on the bar whenever you have two %s and one %s, with or without its quest. It's hidden while on cooldown."],
                                 ItemName(11020, "Evergreen Pouch"), ItemName(11018, "Un'Goro Soil"),
                                 ItemName(11022, "Packet of Tharlendris Seeds"))
                           end,
                           order = 6,
                           width = "full",
                        },
                     },
                  },
               },
            },
            other = {
               type = "group",
               name = L["Other"],
               order = 60,
               args = {
                  hideInCombat = {
                     type = "select",
                     name = L["Hide in combat"],
                     desc = L["Hide the tracker while in combat: never, only inside instances (dungeons, raids, battlegrounds, ...), or always."],
                     values = {
                        never = L["Never"],
                        instances = L["In instances"],
                        always = L["Always"],
                     },
                     order = 1,
                     width = COLUMN_WIDTH,
                     set = function(_, val)
                        mod.db.profile.hideInCombat = val
                        mod:UpdateCombatVisibility()
                     end,
                  },
                  hideInInstances = {
                     type = "select",
                     name = L["Hide in instances"],
                     desc = L["Hide the tracker inside instances (dungeons, raids, battlegrounds, ...): never, when none of your quests are for the instance, or always."],
                     values = {
                        never = L["Never"],
                        noQuests = L["Without quests there"],
                        always = L["Always"],
                     },
                     order = 2,
                     width = COLUMN_WIDTH,
                  },
                  hideBlizzardTracker = {
                     type = "toggle",
                     name = L["Hide Blizzard tracker"],
                     desc = L["Hide the built-in objective tracker. Note that this hides all of its sections, including scenarios and bonus objectives."],
                     order = 3,
                     width = COLUMN_WIDTH,
                     set = function(_, val)
                        mod.db.profile.hideBlizzardTracker = val
                        mod:SetBlizzardTrackerHidden(val)
                     end,
                  },
                  showWhatsNew = {
                     type = "toggle",
                     name = L["Show what's new after updates"],
                     desc = L["Show the list of new features when an update adds some. Turned off by the window's Don't show again checkbox."],
                     order = 4,
                     width = COLUMN_WIDTH,
                     get = function() return not mod.db.global.whatsNewDisabled end,
                     set = function(_, val) mod.db.global.whatsNewDisabled = not val or nil end,
                  },
                  openWhatsNew = {
                     type = "execute",
                     name = L["Show what's new"],
                     desc = L["Open the list of all features added in updates."],
                     order = 4.5,
                     -- The settings window would cover it.
                     func = function()
                        mod:CloseConfig()
                        mod:ShowWhatsNew(true)
                     end,
                  },
                  cmdHeader = { type = "header", name = L["Commands"], order = 90 },
                  cmdDesc = {
                     type = "description",
                     name = L["/mqt toggle  - show/hide the tracker"] .. "\n"
                        .. L["/mqt config  - open settings"] .. "\n"
                        .. L["/mqt wizard  - run the setup wizard"] .. "\n"
                        .. L["/mqt new     - show what's new"],
                     order = 91,
                     fontSize = "medium",
                  },
               },
            },
         },
      },
      -- Size and position are set in Edit Mode, per layout; shown here read-only.
      layout = {
         type = "group",
         name = L["Layout"],
         args = {
            current = {
               type = "description",
               name = function()
                  local size = mod:GetLayoutSettings()
                  return format(L["LAYOUT_SUMMARY"], mod:GetEditModeLayoutName() or UNKNOWN or "?",
                     size.width, size.scale * 100 + 0.5, size.maxHeight)
               end,
               fontSize = "medium",
               width = "full",
               order = 3,
            },
            showScrollbar = {
               type = "toggle",
               name = L["Show scrollbar"],
               desc = L["Show the scrollbar while the mouse is over the tracker and there is more than fits. The mouse wheel scrolls either way."],
               get = function() return mod.db.profile.showScrollbar ~= false end,
               set = function(_, val) mod.db.profile.showScrollbar = val end,
               order = 4,
               width = "full",
            },
         },
      },
      theme = {
         type = "group",
         name = L["Theme"],
         childGroups = "tab",
         args = {
            desc = {
               type = "description",
               name = L["Themes are shared by all profiles. Built-in themes can't be changed; use Edit theme to make an editable copy."],
               order = 0,
            },
            theme = {
               type = "select",
               name = L["Theme"],
               values = function() return mod:GetThemeList() end,
               order = 1,
               get = function()
                  return mod:GetThemeSettings() and mod.db.profile.theme or "blizzard"
               end,
               set = function(_, val) mod:SelectTheme(val) end,
            },
            copyTheme = {
               type = "execute",
               name = function() return IsNotCustom() and L["Edit theme"] or L["Copy theme"] end,
               desc = function()
                  return IsNotCustom() and L["Built-in themes can't be changed. Make an editable copy under a new name."]
                     or L["Make a copy of the selected theme under a new name."]
               end,
               order = 2,
               func = function() mod:ShowNewThemePopup() end,
            },
            renameTheme = {
               type = "input",
               name = L["Rename theme"],
               desc = L["Enter a new name for the selected theme. Profiles using it keep using it."],
               order = 2.5,
               hidden = IsNotCustom,
               get = function() return mod.db.profile.theme end,
               validate = function(_, val)
                  if strtrim(val or "") == mod.db.profile.theme then return true end
                  return mod:ValidateThemeName(val) or true
               end,
               set = function(_, val)
                  if strtrim(val) ~= mod.db.profile.theme then mod:RenameTheme(val) end
               end,
            },
            resetTheme = {
               type = "execute",
               name = L["Reset to Blizzard"],
               desc = L["Change the selected theme to look like the Blizzard theme."],
               confirm = true,
               confirmText = L["Reset the selected theme to look like the Blizzard theme?"],
               order = 3,
               hidden = IsNotCustom,
               func = function() mod:ResetThemeToBlizzard() end,
            },
            deleteTheme = {
               type = "execute",
               name = L["Delete theme"],
               confirm = true,
               confirmText = L["Delete the selected theme? Profiles using it switch to the Blizzard theme."],
               order = 4,
               hidden = IsNotCustom,
               func = function() mod:DeleteTheme() end,
            },
            importTheme = {
               type = "execute",
               name = L["Import theme"],
               desc = L["Paste a theme export string. The theme is added under its own name and selected."],
               order = 5,
               hidden = function() return not mod:CanImportExportThemes() end,
               func = function() mod:ShowThemeImport() end,
            },
            exportTheme = {
               type = "execute",
               name = L["Export theme"],
               desc = L["Show the selected theme as a string to copy and share."],
               order = 6,
               hidden = function() return IsNotCustom() or not mod:CanImportExportThemes() end,
               func = function() mod:ShowThemeExport() end,
            },
            headers = {
               type = "group",
               name = L["Headers"],
               order = 10,
               args = {
                  title = CustomGroup("title", L["Tracker title"], 1),
                  section = CustomGroup("section", L["Section headers"], 2),
                  zone = CustomGroup("zone", L["Zone headers"], 3,
                     L["With zero opacity and no border, zone headers are shown as plain text."]),
               },
            },
            background = BackgroundGroup(11),
            progressBar = {
               type = "group",
               name = L["Progress bars"],
               desc = L["Bars shown for objectives that track progress as a percentage."],
               order = 11.5,
               get = function(info) return mod:GetDisplayTheme().progressBar[info[#info]] end,
               set = function(info, val)
                  mod:GetDisplayTheme().progressBar[info[#info]] = val
                  mod:ApplyLayout()
               end,
               args = {
                  texture = {
                     type = "select",
                     dialogControl = "LSM30_Statusbar",
                     name = L["Bar texture"],
                     values = AceGUIWidgetLSMlists.statusbar,
                     order = 1,
                  },
                  color = ColorOption(L["Bar color"], 2),
                  background = ColorOption(L["Bar background"], 3),
                  textColor = ColorOption(L["Text color"], 4),
                  markerColor = ColorOption(L["Marker color"], 5),
               },
            },
            fonts = {
               type = "group",
               name = L["Fonts"],
               order = 13,
               args = {
                  title = FontGroup("title", L["Tracker title"], 1),
                  module = FontGroup("module", L["Section headers"], 1.5),
                  zone = FontGroup("zone", L["Zone headers"], 2),
                  quest = FontGroup("quest", L["Quest titles"], 3),
                  objective = FontGroup("objective", L["Objectives"], 4),
               },
            },
            colors = {
               type = "group",
               name = L["Colors"],
               order = 14,
               args = {
                  headers = ColorGroup(L["Headers"], 1, {
                     title = TextColor(L["Tracker title"], 1),
                     section = TextColor(L["Section headers"], 2),
                     zone = TextColor(L["Zone headers"], 3),
                     currentZone = TextColor(L["Current zone"], 4),
                  }),
                  quests = ColorGroup(L["Quest titles"], 2, {
                     quest = TextColor(L["Quest title"], 1,
                        L["Quest titles when not colored by difficulty, and tracked recipes."]),
                     completeQuest = TextColor(L["Completed quest"], 2.5,
                        L["Titles of completed quests, when Color completed quests is on."]),
                     questTag = TextColor(L["Quest type"], 2),
                     trivial = TextColor(L["Trivial"], 3),
                     standard = TextColor(L["Standard"], 4),
                     difficult = TextColor(L["Difficult"], 5),
                     verydifficult = TextColor(L["Very difficult"], 6),
                     impossible = TextColor(L["Impossible"], 7),
                  }),
                  objectives = ColorGroup(L["Objectives"], 3, {
                     objective = TextColor(L["Objective"], 1),
                     complete = TextColor(L["Completed objective"], 2),
                     failed = TextColor(L["Failed"], 3),
                     timeLeft = TextColor(L["Time left"], 4),
                  }),
                  other = ColorGroup(L["Other"], 4, {
                     distance = TextColor(L["Distance"], 1),
                     arrow = TextColor(L["Direction arrow"], 2),
                     scrollbar = TextColor(L["Scrollbar"], 3),
                  }),
               },
            },
            contentLayout = {
               type = "group",
               name = L["Layout"],
               desc = L["Spacing of the tracker contents."],
               order = 12,
               get = function(info) return mod:GetDisplayTheme().layout[info[#info]] end,
               set = function(info, val)
                  mod:GetDisplayTheme().layout[info[#info]] = val
                  mod:ApplyLayout()
               end,
               args = {
               padding = {
                  type = "range",
                  name = L["Padding"],
                  desc = L["Space between the tracker's edges and its content, for example to keep it clear of the border."],
                  min = 0, max = 30, step = 1,
                  order = 1,
               },
               sectionSpacing = {
                  type = "range",
                  name = L["Section spacing"],
                  desc = L["Space above each section header (Quests, World Quests, Professions), between sections. Not used above the first section."],
                  min = 0, max = 40, step = 1,
                  order = 20.5,
               },
               sectionHeaderSpacing = {
                  type = "range",
                  name = L["Section header spacing"],
                  desc = L["Space between a section header and the line below it, usually the first zone header."],
                  min = 0, max = 30, step = 1,
                  order = 20.7,
               },
               zoneSpacing = {
                  type = "range",
                  name = L["Zone spacing"],
                  desc = L["Space above each zone header, except the first one below a section header."],
                  min = 0, max = 40, step = 1,
                  order = 21,
               },
               zoneHeaderSpacing = {
                  type = "range",
                  name = L["Zone header spacing"],
                  desc = L["Space between a zone header and its first quest."],
                  min = 0, max = 30, step = 1,
                  order = 22,
               },
               questSpacing = {
                  type = "range",
                  name = L["Quest spacing"],
                  desc = L["Space above each quest title."],
                  min = 0, max = 30, step = 1,
                  order = 23,
               },
               objectiveSpacing = {
                  type = "range",
                  name = L["Objective spacing"],
                  desc = L["Space between objective lines."],
                  min = 0, max = 20, step = 1,
                  order = 24,
               },
               },
            },
         },
      },
   }
   -- Built-in themes show their settings greyed out. (Disabling a tab group
   -- would disable the tab itself, so disable the settings inside.)
   for _, key in ipairs({ "headers", "background", "progressBar", "contentLayout", "fonts", "colors" }) do
      DisableForBuiltIn(options.theme.args[key])
   end
   options.profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(mod.db)
end

----------------------------------------------------------------
-- New theme name popup (copy of the selected theme)
----------------------------------------------------------------

--- Asks for a name and creates an editable copy of the selected theme.
function mod:ShowNewThemePopup()
   local sourceName = self:GetThemeList()[self:GetThemeSettings() and self.db.profile.theme or "blizzard"]
   self:ShowInputDialog({
      text = format(L["Name for the copy of %s:"], sourceName),
      default = self:GetFreeThemeName(format(L["%s (copy)"], sourceName)),
      validate = function(text) return self:ValidateThemeName(text) end,
      onAccept = function(text) self:CreateTheme(text) end,
   })
end

----------------------------------------------------------------
-- Theme import / export windows
----------------------------------------------------------------

local AceGUI = LibStub("AceGUI-3.0")
local ioFrame

-- One window, reused for import and export; returns its edit box.
local function ShowThemeWindow(title, status)
   if ioFrame then ioFrame:Hide() end  -- OnClose releases it
   local frame = AceGUI:Create("Frame")
   frame:SetTitle(title)
   frame:SetStatusText(status)
   frame:SetLayout("Fill")
   frame:SetWidth(500)
   frame:SetHeight(300)
   local box = AceGUI:Create("MultiLineEditBox")
   frame:SetCallback("OnClose", function(widget)
      if ioFrame == widget then ioFrame = nil end
      -- Widgets are pooled; restore the default button label.
      box.button:SetText(ACCEPT)
      if box.themeName then box.themeName:Hide() end
      widget:Release()
   end)
   box:SetLabel("")
   frame:AddChild(box)
   ioFrame = frame
   return frame, box
end

function mod:ShowThemeExport()
   local _, box = ShowThemeWindow(L["Export theme"], L["Press Ctrl-C to copy."])
   box:DisableButton(true)
   box:SetText(self:ExportTheme())
   box:SetFocus()
   box:HighlightText()
end

function mod:ShowThemeImport()
   local frame, box = ShowThemeWindow(L["Import theme"], L["Paste a theme export string and click Import."])
   box.button:SetText(L["Import"])

   -- Name of the pasted theme, right of the button.
   local label = box.themeName
   if not label then
      label = box.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      box.themeName = label
   end
   label:ClearAllPoints()
   label:SetPoint("LEFT", box.button, "RIGHT", 8, 0)
   label:SetPoint("RIGHT", box.frame, "RIGHT")
   label:SetJustifyH("LEFT")
   label:SetText("")
   label:Show()
   box:SetCallback("OnTextChanged", function(_, _, text)
      if strtrim(text) == "" then
         label:SetText("")
         return
      end
      local name, err = self:ParseThemeImport(text)
      if not name then
         label:SetText("|cffff4040" .. err .. "|r")
         return
      end
      local freeName = self:GetFreeThemeName(name)
      if freeName == name then
         label:SetFormattedText(L["Theme: %s"], name)
      else
         label:SetFormattedText(L["Theme: %s (imported as %s)"], name, freeName)
      end
   end)
   box:SetCallback("OnEnterPressed", function(_, _, text)
      local name, err = self:ParseThemeImport(text)
      if not name then
         frame:SetStatusText("|cffff4040" .. err .. "|r")
         return
      end
      self:ImportTheme(text)
      frame:Hide()
   end)
   box:SetFocus()
end

function mod:OptReg(optname, tbl, dispname)
   if dispname then
      optname = APP_NAME .. optname
      AceConfig:RegisterOptionsTable(optname, tbl)
      return AceConfigDialog:AddToBlizOptions(optname, dispname, APP_NAME)
   else
      AceConfig:RegisterOptionsTable(optname, tbl)
      return AceConfigDialog:AddToBlizOptions(optname, APP_NAME)
   end
end

-- The same pages in one tree, for our own settings window.
local DIALOG_APP = APP_NAME .. " Dialog"

local function DialogPage(group, name, order)
   local page = {}
   for k, v in pairs(group) do page[k] = v end
   page.name = name
   page.order = order
   return page
end

----------------------------------------------------------------
-- Settings search (our own window only)
----------------------------------------------------------------

local MAX_RESULTS = 60
local searchText = ""
local searchArgs = {}

-- A name, desc or hidden value: functions are called (errors give nil);
-- strings naming handler methods can't be, so they count as nothing.
local function Resolve(value, info)
   if type(value) == "function" then
      local ok, result = pcall(value, info)
      return ok and result or nil
   end
   return value
end

local function PlainText(text)
   if type(text) ~= "string" then return "" end
   text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
   return text
end

-- All words of the search (lower case) in the text.
local function Matches(text, words)
   text = text:lower()
   for _, word in ipairs(words) do
      if not text:find(word, 1, true) then return false end
   end
   return true
end

local function IsHidden(option, info)
   return Resolve(option.hidden, info) == true or Resolve(option.dialogHidden, info) == true
end

-- What an option can be found by: its name, description and choices.
local function SearchText(option, name, info)
   local parts = { name, PlainText(Resolve(option.desc, info)) }
   local values = option.values
   if type(values) == "table" then
      for _, value in pairs(values) do tinsert(parts, PlainText(value)) end
   end
   return table.concat(parts, "\n")
end

-- Walks a group: path holds the keys of the pages and tabs (for
-- SelectGroup), crumbs the names shown, inline groups included.
local function SearchGroup(group, path, crumbs, words, results)
   local keys = {}
   for key in pairs(group.args or {}) do tinsert(keys, key) end
   table.sort(keys, function(a, b)
      local oa, ob = group.args[a].order or 100, group.args[b].order or 100
      if type(oa) ~= "number" then oa = 100 end
      if type(ob) ~= "number" then ob = 100 end
      if oa ~= ob then return oa < ob end
      return a < b
   end)
   for _, key in ipairs(keys) do
      if #results >= MAX_RESULTS then return end
      local option = group.args[key]
      local info = { unpack(path) }
      tinsert(info, key)
      if not IsHidden(option, info) and option.type ~= "description" then
         local name = PlainText(Resolve(option.name, info))
         if option.type == "group" then
            local inline = option.inline or option.guiInline or option.dialogInline
            local subPath = path
            if not inline then
               subPath = { unpack(path) }
               tinsert(subPath, key)
            end
            local subCrumbs = { unpack(crumbs) }
            if name ~= "" then tinsert(subCrumbs, name) end
            if name ~= "" and Matches(SearchText(option, name, info), words) then
               tinsert(results, { path = subPath, crumbs = subCrumbs, desc = Resolve(option.desc, info) })
            end
            SearchGroup(option, subPath, subCrumbs, words, results)
         elseif name ~= "" and Matches(SearchText(option, name, info), words) then
            local itemCrumbs = { unpack(crumbs) }
            tinsert(itemCrumbs, name)
            tinsert(results, { path = path, crumbs = itemCrumbs, desc = Resolve(option.desc, info) })
         end
      end
   end
end

local SEARCH_PAGES = { "general", "layout", "theme", "profiles" }

local function UpdateSearch(dialogArgs)
   wipe(searchArgs)
   local words = {}
   for word in searchText:lower():gmatch("%S+") do tinsert(words, word) end
   if #words == 0 then return end
   local results = {}
   for _, page in ipairs(SEARCH_PAGES) do
      local group = dialogArgs[page]
      SearchGroup(group, { page }, { group.name }, words, results)
   end
   if #results == 0 then
      searchArgs.none = { type = "description", name = L["No settings found."], order = 1, fontSize = "medium" }
      return
   end
   for i, result in ipairs(results) do
      local path = result.path
      searchArgs["result" .. i] = {
         type = "execute",
         name = table.concat(result.crumbs, " > "),
         desc = type(result.desc) == "string" and result.desc or nil,
         order = i,
         width = "full",
         func = function() AceConfigDialog:SelectGroup(DIALOG_APP, unpack(path)) end,
      }
   end
   if #results >= MAX_RESULTS then
      searchArgs.more = {
         type = "description",
         name = L["More settings match; add words to narrow the search."],
         order = MAX_RESULTS + 1,
      }
   end
end

local function SearchPage(dialogArgs)
   return {
      type = "group",
      name = SEARCH or L["Search"],
      order = 5,
      args = {
         query = {
            type = "input",
            name = SEARCH or L["Search"],
            desc = L["Type words from a setting's name or description and press Enter. Click a result to go to its page."],
            order = 1,
            width = "full",
            get = function() return searchText end,
            set = function(_, val)
               searchText = val or ""
               UpdateSearch(dialogArgs)
            end,
         },
         results = {
            type = "group",
            name = "",
            inline = true,
            order = 2,
            args = searchArgs,
         },
      },
   }
end

function mod:SetupOptions()
   BuildOptions()
   self.optionsMain = self:OptReg(APP_NAME, options.general)
   self:OptReg(": Layout", options.layout, L["Layout"])
   self:OptReg(": Theme", options.theme, L["Theme"])
   self.optionsEnd = self:OptReg(": Profiles", options.profiles, L["Profiles"])
   local dialogArgs = {
      general = DialogPage(options.general, GENERAL or L["General"], 1),
      layout = DialogPage(options.layout, L["Layout"], 2),
      theme = DialogPage(options.theme, L["Theme"], 3),
      profiles = DialogPage(options.profiles, L["Profiles"], 4),
   }
   dialogArgs.search = SearchPage(dialogArgs)
   AceConfig:RegisterOptionsTable(DIALOG_APP, {
      type = "group",
      name = APP_NAME,
      childGroups = "tree",
      args = dialogArgs,
   })
   AceConfigDialog:SetDefaultSize(DIALOG_APP, 860, 640)
end

--- Opens the settings in AceConfigDialog's own window. Blizzard's Settings
--- panel opened from addon code (Settings.OpenToCategory) runs Blizzard's UI
--- panel manager tainted, and the map, shown through the same manager, is
--- then blocked in combat. The settings still appear in Blizzard's AddOns
--- list; opened from there it's the player's own click.
function mod:OpenConfig()
   AceConfigDialog:Open(DIALOG_APP)
end

function mod:CloseConfig()
   AceConfigDialog:Close(DIALOG_APP)
   -- Opened from Blizzard's AddOns list instead.
   if SettingsPanel and SettingsPanel:IsShown() then
      HideUIPanel(SettingsPanel)
   elseif InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then
      InterfaceOptionsFrame:Hide()
   end
end

function mod:NotifyOptionsChanged()
   AceConfigRegistry:NotifyChange(APP_NAME)
   AceConfigRegistry:NotifyChange(APP_NAME .. ": Layout")
   AceConfigRegistry:NotifyChange(APP_NAME .. ": Theme")
   AceConfigRegistry:NotifyChange(DIALOG_APP)
end
