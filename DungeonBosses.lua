--[[
**********************************************************************
MagicQuestTracker - NPC IDs of dungeon bosses (Forever).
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
local mod = LibStub("AceAddon-3.0"):GetAddon("MagicQuestTracker")

-- Inside dungeons Forever hides unit names and GUIDs, and the kill events'
-- GUIDs, from addons. What stays readable is who loot came from
-- (GetLootSourceInfo GUIDs, so NPC IDs) and whether a dead unit is a rare.
-- Rare bosses get no encounter events, so they are recognized by these:
-- NPC ID -> the rare's English name and the other names the lock info may
-- use for it. From the Wowhead NPC data (as also used by the Dungeon
-- Journal and Dungeon Master addons).
mod.DUNGEON_RARE_NPCS = {
   [1720] = { "Bruegal Ironknuckle" },
   [3586] = { "Miner Johnson" },
   [3872] = { "Deathsworn Captain" },
   [4425] = { "Blind Hunter" },
   [4842] = { "Earthcaller Halmgar" },
   [5912] = { "Deviate Faerie Dragon" },
   [6228] = { "Dark Iron Ambassador" },
   [6488] = { "Fallen Champion" },
   [6489] = { "Ironspine" },
   [6490] = { "Azshir the Sleepless" },
   [7354] = { "Ragglesnout" },
   [8923] = { "Panzor the Invincible" },
   [9217] = { "Spirestone Lord Magus" },
   [9218] = { "Spirestone Battle Lord" },
   [9219] = { "Spirestone Butcher" },
   [9596] = { "Bannok Grimaxe" },
   [9718] = { "Ghok Bashguud" },
   [10080] = { "Sandarr Dunereaver" },
   [10081] = { "Dustwraith" },
   [10082] = { "Zerillis" },
   [10263] = { "Burning Felguard" },
   [10376] = { "Crystal Fang" },
   [10393] = { "Skul" },
   [10509] = { "Jed Runewatcher" },
   [10558] = { "Hearthsinger Forresten" },
   [10809] = { "Stonespine" },
   [11467] = { "Tsu'zee" },
   [12237] = { "Meshlok the Harvester" },
   [14506] = { "Lord Hel'nurath" },
   [14516] = { "Death Knight Darkreaver", "Darkreaver" },
   [16042] = { "Lord Valthalak" },
   [16059] = { "Theldren" },
   [16080] = { "Mor Grayhoof" },
   [16097] = { "Isalien" },
   [16101] = { "Jarien and Sothos", "Jarien", "Sothos" },
   [16118] = { "Kormok" },
   [247032] = { "Lyn the Ignored" },
   [247412] = { "Mopes" },
   [250034] = { "Tunnelweb Matriarch" },
   [253218] = { "Izha'Rel and Tor'Rel", "Izha'Rel", "Tor'Rel", "Ravasaur Hunters" },
   [255699] = { "Lordaeron Captain" },
   [259281] = { "War Handler Ashka", "Handler Ashka" },
   [261809] = { "Nanaya" },
   [261993] = { "King Op" },
   [262716] = { "Kroog" },
   [264172] = { "Umbra" },
   [264177] = { "Gill" },
   [269104] = { "Moontouched Wanderer" },
   [269111] = { "Gortek the Apprentice", "Gortek" },
   [269151] = { "Sabella No-Eyes", "Sabella" },
   [260468] = { "\"Pyromancer\" Braxton", "Pyromancer Braxton" },
}

-- Each dungeon's rares (by instance ID), for those that aren't bosses in
-- its lock info: they're still listed, and credited when looted.
mod.DUNGEON_INSTANCE_RARES = {
   [33] = { 3872 },                                   -- Shadowfang Keep
   [34] = { 1720 },                                   -- The Stockade
   [43] = { 5912 },                                   -- Wailing Caverns
   [47] = { 4425, 4842 },                             -- Razorfen Kraul
   [90] = { 6228 },                                   -- Gnomeregan
   [129] = { 7354 },                                  -- Razorfen Downs
   [189] = { 6490, 6488, 6489 },                      -- Scarlet Monastery
   [209] = { 10082, 10080, 10081 },                   -- Zul'Farrak
   [229] = { 9219, 9218, 9217, 10376, 9596, 9718, 10263, 10509 },  -- Blackrock Spire
   [329] = { 10558, 10393, 10809 },                   -- Stratholme
   [429] = { 11467 },                                 -- Dire Maul
   [2970] = { 260468, 264177, 264172 },
   [2974] = { 269104, 250034, 247412, 269151, 269111 },  -- Blackmaw Hold
   [2999] = { 255699 },
   [3039] = { 262716 },
}

-- The bosses of DUNGEON_WINGS (Data.lua), by English name: their names in
-- the client's language are learned from these, so the wings work on other
-- clients too.
mod.DUNGEON_WING_NPCS = {
   ["Alzzin the Wildshaper"] = 11492,
   ["Arcanist Doan"] = 6487,
   ["Archivist Galford"] = 10811,
   ["Azshir the Sleepless"] = 6490,
   ["Balnazzar"] = 10813,
   ["Bannok Grimaxe"] = 9596,
   ["Baroness Anastari"] = 10436,
   ["Baron Rivendare"] = 10440,
   ["Bloodmage Thalnos"] = 4543,
   ["Cannon Master Willey"] = 10997,
   ["Captain Kromcrush"] = 14325,
   ["Cho'Rush the Observer"] = 14324,
   ["Crystal Fang"] = 10376,
   ["Fallen Champion"] = 6488,
   ["General Drakkisath"] = 10363,
   ["Ghok Bashguud"] = 9718,
   ["Gizrul the Slavener"] = 10268,
   ["Goraluk Anvilcrack"] = 10899,
   ["Guard Fengus"] = 14321,
   ["Guard Mol'dar"] = 14326,
   ["Guard Slip'kik"] = 14323,
   ["Gyth"] = 10339,
   ["Halycon"] = 10220,
   ["Hearthsinger Forresten"] = 10558,
   ["Herod"] = 3975,
   ["High Inquisitor Fairbanks"] = 4542,
   ["High Inquisitor Whitemane"] = 3977,
   ["Highlord Omokk"] = 9196,
   ["Houndmaster Loksey"] = 3974,
   ["Hydrospawn"] = 13280,
   ["Illyanna Ravenoak"] = 11488,
   ["Immol'thar"] = 11496,
   ["Interrogator Vishas"] = 3983,
   ["Ironspine"] = 6489,
   ["Jed Runewatcher"] = 10509,
   ["King Gordok"] = 11501,
   ["Lethtendris"] = 14327,
   ["Lord Hel'nurath"] = 14506,
   ["Lord Valthalak"] = 16042,
   ["Magister Kalendris"] = 11487,
   ["Magistrate Barthilas"] = 10435,
   ["Maleki the Pallid"] = 10438,
   ["Malor the Zealous"] = 11032,
   ["Mother Smolderweb"] = 10596,
   ["Nerub'enkan"] = 10437,
   ["Overlord Wyrmthalak"] = 9568,
   ["Postmaster Malown"] = 11143,
   ["Prince Tortheldrin"] = 11486,
   ["Pusillin"] = 14354,
   ["Pyroguard Emberseer"] = 9816,
   ["Quartermaster Zigris"] = 9736,
   ["Ramstein the Gorger"] = 10439,
   ["Scarlet Commander Mograine"] = 3976,
   ["Shadow Hunter Vosh'gajin"] = 9236,
   ["Skul"] = 10393,
   ["Solakar Flamewreath"] = 10264,
   ["Spirestone Battle Lord"] = 9218,
   ["Spirestone Butcher"] = 9219,
   ["Spirestone Lord Magus"] = 9217,
   ["Stomper Kreeg"] = 14322,
   ["Stonespine"] = 10809,
   ["Tendris Warpwood"] = 11489,
   ["The Beast"] = 10430,
   ["The Unforgiven"] = 10516,
   ["Timmy the Cruel"] = 10808,
   ["Tsu'zee"] = 11467,
   ["Urok Doomhowl"] = 10584,
   ["Warchief Rend Blackhand"] = 10429,
   ["War Master Voone"] = 9237,
   ["Zevrim Thornhoof"] = 11490,
}
