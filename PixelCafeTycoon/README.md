# PIXEL CAFE TYCOON — Full Roblox Project (Folder)

A multiplayer gaming-cafe simulator: every player gets a furnished cafe on a
shared street, NPC customers walk in and sit at gaming stations, stations pay
into a register, players expand/upgrade/hire staff, go offline (max 12h), and
rebirth into a Franchise with income reaching Qa/Qi/Sx and beyond.

## How to open & test (choose one)

### Option A — Instant play (easiest)
Open `PixelCafeTycoon.rbxlx` (included in this folder) in Roblox Studio and
press **Play**. Everything is already inside.

### Option B — Rojo (for editing the source)
1. Install the Rojo Studio plugin and the Rojo/Roda CLI on your computer.
2. From this folder run: `rojo serve` (or `roda serve`)
3. In Studio, open an empty baseplate and connect the Rojo plugin.

## Source layout
- `src/shared/BigNum.lua` — mantissa×10^exponent money (quadrillion+ safe)
- `src/shared/Config.lua` — economy formulas, costs, gamepass ID slots
- `src/server/CafeBuilder.lua` — street, furnished cafes, stations, people rigs
- `src/server/Main.server.lua` — server: economy, NPCs, staff, offline, saves
- `src/client/Main.client.lua` — UI: top bar, COLLECT, management panel

## Before publishing (owner checklist)
1. Create GamePasses on the Creator Dashboard (2x Cash, Auto Collect, VIP),
   paste their IDs into `Config.PASSES`.
2. Enable **Studio API Access** only if you want to test DataStore saves in
   Studio; real saves work automatically in the live game.
3. Test with 2+ players (Studio: Test tab → multi-player) — each must receive
   a different cafe plot.
4. Set the game icon/thumbnail and name on the Creator Dashboard.
5. Play one full loop: customer sits → register grows → COLLECT → buy station
   → upgrade → hire staff → station breaks → repair → daily → rebirth message.

See `TESTING.md` for the exact test script used during development.
