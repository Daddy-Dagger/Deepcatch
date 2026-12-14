# Deep Catch

Roblox Studio game project (Luau) — **Environment + Phase 1 & Phase 2**.

## Structure
- `src/ReplicatedStorage/GameConfig.luau` (`ModuleScript`) — all tunable game constants
- `src/ServerScriptService/AquariumService.luau` (`ModuleScript`) — plot assignment, cash/sec, size & mutation rolls, aquarium visuals
- `src/ServerScriptService/CatchServer.server.luau` (`Script`) — fish spawning, pier trigger hitboxes, steering, bite & pull validation
- `src/StarterPlayer/StarterPlayerScripts/CatchClient.client.luau` (`LocalScript`) — HUD, side-view camera, mobile/PC controls, reveal UI, aquarium panel
