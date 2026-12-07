# Testing — Pixel Café Tycoon v2.0

## Verified in the sandbox (automated)

- **Lua syntax**: all 10 source files parse cleanly (luaparser).
  Luau `+=`/`-=` were rewritten as plain assignments so the files are
  valid in both plain Lua and Luau.
- **Build**: Roda builds `default.project.json` → `PixelCafeTycoon.rbxlx`
  (102 KB, double v1). Grep of the place file confirms all modules are
  embedded: CityBuilder, PeopleBuilder, UITheme, HUD, Panels,
  competition + admin code, spawn plaza, mountains.
- **Economy maths** (from v1, unchanged engine): BigNum formatting,
  Qa-scale arithmetic, comparisons, and serialize round-trips were
  executed in a real Lua VM.

## Code-reviewed by hand this round

- 12-plot layout maths: café centres every 72 studs from −396 to +396,
  N-S streets placed exactly in the gaps between cafés, avenues/park/
  arena/plaza checked for overlap against café footprints.
- Competition loop: orbs connect their own Touched handler (including
  respawned orbs), rewards and winner bonus pay through the same
  server-side cash function as everything else.
- Admin: buttons only appear after the server fires AdminToggle, and
  every AdminAction is re-checked with `Config.IsAdmin` server-side.
- Client/server remote contract checked name-by-name (Action, Notify,
  GetState, Redeem, AdminToggle, AdminAction) and every GetState field
  the UI reads is actually sent.

## Needs Roblox Studio (cannot be done from the sandbox)

- Press Play: walk the city, check the arena sign countdown, join an
  Orb Rush when it starts, buy a station on the pad, collect.
- Test tab → 12 players: confirm all 12 cafés claim and signs show
  the right owner names.
- As the owner (after setting your Roblox name in Config): the gold
  ADMIN button should appear within a second of joining.
- DataStore saves only work in a published place with Studio API
  access enabled (Game Settings → Security). Offline earnings and
  code-redemption memory need that too.
- Phone check: panels are sized for typical screens; on a very small
  phone the Manage panel may need the game in landscape.
