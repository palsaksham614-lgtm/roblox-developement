# Testing performed / to perform

## Automated (done in the dev sandbox)
- [x] Every Luau file parsed with a Lua parser — no syntax errors
- [x] Project assembled with `roda build` into a valid `.rbxlx`
- [x] Built place file inspected: server script, client script, shared
      modules, spawn and baseplate all present
- [x] Economy formulas unit-checked by reading Config/BigNum (formatting,
      compare/add/mul at exponent scale, offline cap constant = 12h)

## In Studio (owner should confirm — needs the real engine)
1. Press Play. You spawn on the street; your cafe sign shows your name.
2. Within ~10 seconds an NPC walks in, sits at Station 1 (light turns yellow).
3. Wait ~30s: top bar Register value grows. Press COLLECT → Cash increases.
4. MANAGE CAFE → Buy Gaming Station (150) → a second furnished station appears.
5. Buy Upgrade: monitors/tower glow change colour (Tier 2).
6. Hire Cleaner (5K, may need to collect a few times): staff NPC wanders cafe.
7. When a station breaks (red light + toast), walk to it and use Repair prompt.
   With a Technician hired it auto-repairs instead.
8. DAILY button grants a reward once, then refuses for 20h.
9. Stop and press Play again: progress persists in live game via DataStore
   (in Studio only if API access is enabled).
10. Multiplayer: Test tab → 2 players. Different plots, separate cafes/cash.
11. Mobile: device emulator — top bar and MANAGE panel must be tappable.

## Known v1 limits (honest)
- Tournaments arena is decorative in v1 (arena room/sign exist); the playable
  tournament minigames are the first post-launch update.
- Trading and employee-friend jobs are designed but not in v1; staff are NPCs.
- GamePass IDs are 0 (disabled) until the owner creates the passes.
