# Magic Quest Tracker

A replacement for the built-in objective tracker, for WoW Retail and Classic Forever.

It looks and behaves like the tracker you know, but lists every quest in your log grouped by zone, sorted the way you want, in a scrollable window you place in Edit Mode. A setup wizard gets you started: pick Blizzard's look or a theme, then tick the features you want.

## What it shows

- **All your quests, grouped by zone**, with the current zone first if you like. Zones sort by lowest quest level, name or distance; quests sort by level, name or distance to their next location.
- **Three views**: all quests, current zone only, or only the quests you track (like the built-in tracker). Middle-click the title to switch.
- **Sections like the built-in tracker**: Quests, Campaign, World Quests, Bonus Objectives, Scenarios, Achievements and Professions, each collapsible.
- **Optional extra sections**:
  - **Focused / Tracked** on top, for the focused quest alone or with your watched quests.
  - **Timed**, for quests with a time limit, least time left first, as a bar that empties or as text.
  - **Completed**, for quests ready to turn in.
  - **Travel**, for quests that were complete the moment you accepted them (breadcrumbs, deliveries).
- **Quest details at a glance**: level with type suffix (`[33D]` dungeon, `[60R]` raid, `+` elite/group, `H` heroic), quest type in the title, and optional distance and direction arrow.
- **Filters**: hide quests outside the current zone, quests too hard (red) or too easy (gray), and fold every zone but the current one when you change zones.

## Working with quests

- **Left-click** a quest for its details window: objectives, description, rewards (with a note when XP is reduced), and buttons to show it on the map, focus, track, share or abandon it.
- **Ctrl-click** to navigate there: a TomTom waypoint, Blizzard's navigation, or both. The TomTom waypoint follows the quest while it is focused, on to the next objective area and then the turn-in, and is removed when the quest is turned in or abandoned.
- **Shift-click** to link the quest in chat. **Right-click** for a menu, including a Wowhead link ready to copy.
- **Right-click the title or the Quests header** for views, filters and settings.

## Quest items

- **Item buttons** on quests with a usable item, at the right edge of the quest title, like the built-in tracker.
- **Quest item bar**: a separate bar with up to five buttons you can bind keys to. The first holds the focused or nearest quest's item, the others the items of nearby quests. Move and size it in Edit Mode.

## Look

- **Themes**: Blizzard's header art, or dark themes such as Solarized Dark, Nord, Dracula, Gruvbox Dark, Catppuccin Mocha, Tokyo Night, One Dark, Monokai, Everforest Dark, Rose Pine, Kanagawa Dragon, Tomorrow Night and Zenburn. Copy any of them to make your own.
- **Custom themes** set bar textures and colors, fonts (face, size, outline) for each kind of line, text colors (per quest difficulty if you like), and the background with its border and opacity.
- **Headers**: counts such as Quests (12/25), fold icons (triangle, chevron, plus / minus or Blizzard's button) on the left, right or after the title, and zone headers that can be hidden.
- **Layout**: spacing between zones, headers, quests and objectives. Scrollbar shown on mouseover or never.
- **Out of the way**: quest markers, find group and voiceover buttons can stay hidden until the mouse is over the tracker. The tracker can hide in combat and inside instances.

## Retail

- World quests (in the current area and tracked) and bonus objectives in their own sections. World Quests can sit above your quests.
- Campaign quests in a Campaign section of their own.
- Scenarios (delves, open world scenarios, ...) in a section on top. In Mythic+ and Proving Grounds the tracker steps aside for Blizzard's scenario block.

## Classic Forever

- **Dungeon section** listing the bosses of the dungeon you're in, checked off as they die. Scarlet Monastery, Dire Maul, Stratholme and Blackrock Spire list only the wing you entered.
- **Run stats**: kill XP, quest XP, coins, loot value, deaths and time, with per-hour rates on hover and a summary you can post to your group.
- Quests that were not in original Classic are marked with an infinity sign.
- The Un'Goro herb pouch shows on the quest item bar while you have what it needs.

## Works with other addons

All optional.

- **TomTom**: waypoints for quests.
- **QuestieDB**: quests count as local when their objectives are in your zone, and quests the game gives no item button get one for the item they need.
- **Kerzo Classic Quest Log**: left-click opens the quest there.
- **Spoken Quests**: its play button on quests with a voiceover.

## Position and size

The tracker is moved in Blizzard's Edit Mode (game menu or `/editmode`). Position, width, maximum height and scale are saved per Edit Mode layout. The dialog's "Match Blizzard tracker" button moves it to where the built-in tracker sits and copies its height. Outside Edit Mode the tracker hides when there is nothing to track.

## Commands

- `/mqt config` - open settings
- `/mqt wizard` - run the setup wizard
- `/mqt new` - show what's new
- `/mqt toggle` - show/hide the tracker contents
- `/mqt newrun` - (Forever) start a new dungeon run: stats and kills from now

After an update, a What's New window lists new features with a switch to turn each one on. Nothing new is enabled without you.

## Good to know

**Fewer errors in combat.** Blizzard blocks some actions in combat once an addon has touched parts of its UI ("taint"), which shows up as "action blocked" errors and a map that won't open. To avoid that:

- Clicking a quest opens the details window instead of the map. Its map button only works out of combat. You can switch left-click back to opening the map in the settings, behind a warning.
- `/mqt config` opens the settings in their own window. They are still listed under AddOns in Blizzard's panel.
- The right-click menus are the addon's own.
- Changing the focused quest in combat takes effect when combat ends.

**Item buttons in combat.** Using a quest item is protected, so the buttons can't be moved, shown or hidden in combat. While one is shown in combat, the tracker doesn't update, scroll, collapse or move; it catches up when combat ends. Item buttons can be turned off in the options.

## License

Copyright (C) 2026 NeoTron

MagicQuestTracker is free software: you can redistribute it and/or modify it under the terms of the
GNU General Public License as published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version. See [LICENSE](LICENSE) for the full text.

## Credits

The infinity sign texture (`Textures/Infinity.tga`) and the idea of marking quests new to WoW Forever
come from Forever Quest Tint by xanastar (GPLv3).
