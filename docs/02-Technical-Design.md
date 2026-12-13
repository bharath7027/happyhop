# Happy Hop: Technical Design

## Layering
SwiftUI draws menus and HUD. SpriteKit draws the world. `GameSession` (@Observable) owns the phase (home, playing, paused, gameOver), score and coins, and connects `GameScene` to `ScoreManager`, `AudioManager` and `HapticsManager`. The scene reports events through the `GameSceneDelegate` protocol (weak reference, so no retain cycle).

## Folders
App (`HappyHopApp`), Views (Root, Home, HUD, Pause, GameOver, UIComponents), Game (`GameScene`, `GameSession`, `PlayerNode`, `ScrollLayer`, `TextureFactory`, `Tuning`/`Difficulty`), Models (`ObstacleKind`), Managers (Score, Audio, SoundSynth, Haptics), Resources (assets, `Palette`).

## Rendering
Fixed logical height of 400 pt. The `world` node is scaled to `size.height / 400`, so every device shows the same vertical layout. Art is drawn once with CoreGraphics. Parallax layers (`ScrollLayer`) tile seamless textures at speed factors 0.05, 0.12, 0.25 and 1.0.

## Physics (manual)
Jump vJump vJump vJump vJump vJump vJump vJumpwnJump vJump vJump vJump vJumpe aJump vJumps. Forgiving hitboxes. 0.12 s jump buffer. Delta time is clamped to 1/30 s.

## Difficulty
speed = 240 + 200(1 - e^(-t/100)). Gaps are speed x (1.0 to 1.8) x ease, where ease is 1.5 for the first 30 s and falls to 1 by 60 s. Rocks and mushrooms only until 20 s. Boxes after that. Pairs only from 45 s and only when a single jump clears them.

## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## Pers## done)
- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [x] Req- [ons- [x] Req- [x] Reqtti)
- [x] GameSession (phases, pause/resume countdown, auto-pause)
- [x] Views: Home, HUD, Pause, Game Over
- [x] App icon (`Tools/make_icon.swift`)
- [x] Build and launch on simulator
