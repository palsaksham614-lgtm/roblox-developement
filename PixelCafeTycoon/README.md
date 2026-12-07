# PIXEL CAFÉ TYCOON v2.0 — a real tycoon city

A 12-player gaming-café tycoon for Roblox. Every player gets their own
café on Café Row, NPC gamers walk in and pay, and the whole map is a
living city: streets, shops, a park, an esports arena with live
competitions, and a ring of snow mountains around everything.

## How to open it (no tools to install)

1. Download this folder (or the ZIP in the repo root).
2. In Roblox Studio choose **File → Open from File** and pick
   `PixelCafeTycoon.rbxlx`.
3. Press **Play**. Press **Stop**, then use **Server → Players (12)**
   under the Test tab to simulate a full server.

## What is in v2

- **12 player cafés** on Café Row (spawning in the middle plaza).
- **A proper city**: road grid, lamp posts, traffic lights, parked
  cars, 30+ buildings with lit windows and shop signs (Noodle Bar,
  PC Parts, Bubble Tea...), Pixel Park with fountain and trees.
- **Esports Arena in the centre**: every ~2.5 minutes an **Orb Rush**
  competition starts — gold orbs appear in the arena for 60 seconds,
  whoever collects the most wins bonus cash. Follow the arena sign
  and the on-screen notices.
- **Mountains** with snow caps surround the city.
- **Tycoon UI like the big games**: cash/star pills on top, big
  SHOP / MANAGE / EXPAND / CODES buttons on the left, REBIRTH / VIP /
  MY CAFE / SETUP on the right, register + COLLECT bar and a
  cafe-level XP bar at the bottom.
- **Tabbed Manage panel**: Stations, Upgrades, Staff, Rewards.
- **Admin panel — owner only** (gold ADMIN button, top-left). Expandable
  sections: cash cheats, café boosts, start a competition, announce
  to the whole server. The server double-checks the owner, so normal
  players can never use it.

## ⚑ Make yourself admin

Open `src/shared/Config.lua` and put **your Roblox username** in
`ADMIN_USERNAMES` (or your numeric UserId in `ADMIN_USERIDS` — safest,
it never changes). The one pre-filled is the repo owner's GitHub name;
change it to your actual Roblox name or the gold button won't appear.

## The game loop

Buy stations → customers sit and pay into the register → COLLECT →
upgrade all PCs (7 tiers) → snack bar, cleaner, technician, manager →
expand to 18 stations → daily rewards + codes (`PIXEL`, `GAMER`,
`CAFE2026`) → Franchise rebirth for permanent +50%-per-star earnings.
Offline earnings up to 12 hours. Numbers scale past quadrillions.

## Making money (gamepasses)

In `src/shared/Config.lua`, `Config.PASSES` holds three pass IDs
(2x Cash, Auto Collect, VIP). Create the passes on the Creator
Dashboard, paste the IDs there, rebuild/reopen the place file, done —
ownership is checked on the server.

## Project layout

```
src/shared/   BigNum.lua (huge-number maths), Config.lua (all prices)
src/server/   Main.server.lua (economy, NPCs, competitions, admin)
              CafeBuilder.lua (street + one café), CityBuilder.lua
              (city, arena, mountains), PeopleBuilder.lua (NPC rigs)
src/client/   Main.client.lua + ui/ (UITheme, HUD, Panels)
PixelCafeTycoon.rbxlx   the ready-to-open place file
default.project.json    Rojo/Roda project map
TESTING.md              what was verified and how
```
