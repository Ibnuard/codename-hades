# Codename Zeus — Architecture & Game Design Plan

> Greek-mythology rogue-lite Triple Triad with Balatro-style boons, chain combos, type synergies, and juicy cartoonist presentation (Hades 2 / Slay the Spire aesthetic).

---

## 1. Game Design Summary

### 1.1 Core Loop

```mermaid
flowchart LR
    A[Start Run] --> B[Map Node Select]
    B --> C[Battle: Triple Triad 3x3]
    C --> D{Win?}
    D -- No --> E[Run Over → Meta Progress]
    D -- Yes --> F[Boon Reward Choice max 5]
    F --> G[Choose Next Map Path]
    G --> B
    E --> H[Unlock Content / Meta]
    H --> A
```

### 1.2 Battle Rules (Modernized Triple Triad)

| Aspect        | Rule                                                                                             |
| ------------- | ------------------------------------------------------------------------------------------------ |
| Board         | 3×3 grid (9 cells)                                                                               |
| Card values   | 4 directional: top/right/bottom/left, range 1–10 (A=10)                                          |
| Capture       | Placed card compares its edge vs adjacent enemy card's opposing edge. Higher captures.           |
| Hand          | Player: 5 cards drawn from current deck. Enemy: 5 cards hidden until played.                     |
| Items         | 2 active item slots — usable once per battle (e.g. peek enemy hand, flip a card, boost a value). |
| First turn    | Random coin flip (juicy animation).                                                              |
| Win condition | Most cards on board when grid full.                                                              |

### 1.3 Modern Combo Layer

**Chain Captures:**

- When a placed card captures an enemy card, that newly-captured card's adjacent enemy cards are re-evaluated.
- If the newly-captured card now has a higher edge than its neighbors → chain capture.
- Chains create cascade animations (Balatro-like score popups, screen shake intensifies with chain length).
- Combo multiplier: `scoreGain = baseCaptures × chainDepth`. Shown as floating "×2!", "×3!" text.

**Type Synergies:**

- Cards have a `Faction` (Olympian, Titan, Underworld, Monster, Hero).
- Synergy bonuses trigger when ≥2 same-faction cards are on grid:
  - Olympians: each Olympian on grid grants +1 to its highest edge.
  - Titans: Titan cards can't be captured by cards with value ≤ 5.
  - Underworld: when an Underworld card is captured, it drags one adjacent enemy card down with it (mutual capture).
  - Monsters: Monsters deal "fear" — adjacent enemy cards get -1 to all edges while Monster is present.
  - Heroes: Hero cards gain +1 all edges if adjacent to a Monster (slayer bonus).
- Synergy status shown as glowing faction-colored aura on cards.

**Card Passives:**

- Each rare/legendary card has an optional `Passive` — a persistent rule modifier while that card is on board.
- Example: "Athena — Wisdom: Cards you control adjacent to Athena gain +1 to their lowest edge."

### 1.4 Boons (Joker System)

- Max **5 boons** equipped simultaneously.
- Earned after each battle victory: choose 1 of 3 offered boons.
- Boons are **run-scoped** (lost on death), like Balatro jokers.
- Boon types:
  - **Flat bonuses** — "+1 to all Olympian card edges."
  - **Conditional triggers** — "When you chain-capture 2+ cards, gain 1 extra item charge."
  - **Economy** — "Skip a battle, earn 1 extra boon slot temporarily."
  - **Risk/Reward** — "Your cards with value ≤ 3 become value 5, but Titans lose -2 all edges."
  - **Wildcard** — "Once per battle, treat one of your card edges as A (10)."

### 1.5 Run Progression (Slay the Spire-style)

```mermaid
flowchart TD
    M1[Map 1: 3 path choices] --> M2A[Node A: Battle]
    M1 --> M2B[Node B: Elite Battle]
    M1 --> M2C[Node C: Mystery/Item Shop]
    M2A --> M3[Map 2: branch]
    M2B --> M3
    M2C --> M3
    M3 --> M4[Boss Battle]
    M4 --> Act2[Act 2 — harder pool]
```

- **Node types**: Battle, Elite Battle (stronger deck, better boon reward), Shop (spend coins on items/card swaps), Mystery (random event), Rest (heal item charges / remove card).
- **Acts**: Each act = ~4-6 nodes ending in a Boss. Boss gives guaranteed legendary boon.
- **Deck building during run**: After some battles, option to add 1 card to deck or remove 1 card. Deck grows from 5 → up to ~15.
- **Difficulty escalation**: Later acts unlock enemy passives, board hazards (one cell is "cursed" — -1 to all edges placed there), elite enemy boons.

### 1.6 Enemy AI

- Enemies have a deck of 5 cards (faction-themed).
- AI strategy: heuristic-based — evaluate each playable card × each empty cell, pick move maximizing captures (with chain depth consideration).
- Different enemy "personalities":
  - Aggressive: maximizes immediate captures.
  - Defensive: places cards to minimize player's future capture potential.
  - Synergy-aware: prioritizes same-faction adjacency.
- AI difficulty scales with act. Boss AI uses lookahead (minimax depth 2-3).

---

## 2. Tech Stack

| Layer            | Choice                                             | Reason                                                             |
| ---------------- | -------------------------------------------------- | ------------------------------------------------------------------ |
| Framework        | Flutter (stable channel)                           | Cross-platform, performant UI                                      |
| Game engine      | Flame 1.x                                          | 2D game engine, integrates with Flutter, good for card/board games |
| State management | Riverpod 2.x                                       | Compile-safe, testable, decouples logic from UI                    |
| Architecture     | Clean Architecture (domain → state → presentation) | Pure Dart game logic, testable without Flame                       |
| Audio            | `flame_audio` or `audioplayers`                    | SFX + music                                                        |
| Persistence      | `shared_preferences` + JSON                        | Meta-progress, run save                                            |
| Routing          | `go_router`                                        | Menu → Run → Battle navigation                                     |
| Testing          | `flutter_test`, domain layer fully unit-testable   | Game logic correctness is critical                                 |

### 2.1 Why Separate Domain from Flame?

Game logic (capture rules, combos, synergy) must be **pure Dart** with zero Flame/Flutter dependency. Reasons:

- Unit-testable at high speed (no widget rendering).
- Logic can be shared/simulated for AI, tutorial replays, balance testing.
- Flame components become thin renderers that observe state changes.

---

## 3. Folder Structure

```
lib/
├── main.dart
├── app.dart                      # MaterialApp, router, theme
├── core/
│   ├── constants.dart            # grid size, max boons, max items
│   ├── theme.dart                # colors, gradients (cartoonist Hades 2 palette)
│   ├── utils/
│   │   ├── rng.dart              # seedable RNG for deterministic tests
│   │   └── extensions.dart
│   └── errors.dart
├── domain/                       # PURE DART — no Flutter/Flame
│   ├── cards/
│   │   ├── card.dart             # GameCard: values, faction, passive, rarity
│   │   ├── card_pool.dart        # all card definitions
│   │   └── faction.dart          # enum + synergy rules
│   ├── board/
│   │   ├── board.dart            # 3x3 grid state
│   │   ├── cell.dart
│   │   └── placement.dart        # placement result, captures
│   ├── combat/
│   │   ├── capture_resolver.dart # edge comparison + chain capture logic
│   │   ├── synergy_engine.dart   # faction synergy re-evaluation
│   │   ├── combo_calculator.dart # chain depth, multipliers
│   │   └── battle_simulator.dart # pure-function: state in → state out
│   ├── boons/
│   │   ├── boon.dart             # Boon: id, trigger, modifier fn
│   │   ├── boon_pool.dart
│   │   └── boon_context.dart     # context passed to boon eval
│   ├── items/
│   │   └── active_item.dart
│   ├── entities/
│   │   ├── player.dart           # deck, boons, items, hp?/charges
│   │   └── enemy.dart            # deck, ai personality
│   ├── ai/
│   │   ├── enemy_ai.dart         # interface
│   │   ├── heuristic_ai.dart
│   │   └── minimax_ai.dart       # boss
│   ├── run/
│   │   ├── run_state.dart        # current act, map, deck, boons
│   │   ├── map_node.dart         # node type, connections
│   │   ├── run_map.dart          # branching graph
│   │   └── run_generator.dart
│   └── meta/
│       └── meta_progress.dart    # unlocks, unlocks persistence
├── state/                        # Riverpod providers
│   ├── providers/
│   │   ├── run_provider.dart     # run lifecycle, map navigation
│   │   ├── battle_provider.dart  # battle state, turn, actions
│   │   ├── deck_provider.dart
│   │   ├── boon_provider.dart
│   │   └── meta_provider.dart
│   └── notifiers/
│       ├── battle_notifier.dart  # dispatches to domain, emits states
│       └── run_notifier.dart
├── presentation/                 # Flame + Flutter UI
│   ├── flame/
│   │   ├── zeus_game.dart        # FlameGame root
│   │   ├── components/
│   │   │   ├── board_component.dart
│   │   │   ├── card_component.dart
│   │   │   ├── hand_component.dart
│   │   │   ├── cell_component.dart
│   │   │   ├── particle_burst.dart   # capture explosion
│   │   │   ├── score_popup.dart      # floating combo text
│   │   │   ├── screen_shake.dart
│   │   │   └── boon_icon_component.dart
│   │   ├── effects/
│   │   │   ├── card_flip_effect.dart
│   │   │   ├── capture_flash.dart
│   │   │   ├── chain_lightning.dart  # chain capture visual link
│   │   │   └── synergy_aura.dart
│   │   └── camera.dart
│   ├── screens/
│   │   ├── main_menu_screen.dart
│   │   ├── run_map_screen.dart       # Flutter overlay, StS-style branching path
│   │   ├── battle_screen.dart        # hosts FlameGame + HUD overlays
│   │   ├── boon_reward_screen.dart
│   │   ├── shop_screen.dart
│   │   └── game_over_screen.dart
│   ├── widgets/                      # Flutter UI widgets
│   │   ├── hud.dart                  # turn indicator, score, item buttons
│   │   ├── card_widget.dart          # Flutter card preview (menus)
│   │   ├── boon_card.dart
│   │   ├── item_slot.dart
│   │   └── dialog_overlay.dart
│   └── audio/
│       └── audio_manager.dart
├── data/                             # JSON content + asset paths
│   ├── cards/
│   │   ├── olympians.json
│   │   ├── titans.json
│   │   ├── underworld.json
│   │   ├── monsters.json
│   │   └── heroes.json
│   ├── boons.json
│   ├── items.json
│   ├── enemies.json
│   └── asset_paths.dart
└── injection.dart                    # Riverpod provider wiring
```

---

## 4. Domain Layer Design (Pure Dart)

### 4.1 Core Types

```dart
// domain/cards/faction.dart
enum Faction { olympian, titan, underworld, monster, hero }

// domain/cards/card.dart
class GameCard {
  final String id;
  final String name;
  final Faction faction;
  final CardValues values; // top, right, bottom, left (1-10)
  final Rarity rarity;
  final Passive? passive;
  // synergy modifiers applied dynamically by SynergyEngine, NOT stored
}

// domain/board/board.dart
class Board {
  final List<BoardCell> cells; // length 9, row-major
  GameCard? cardAt(int row, int col);
  PlayerSide ownerAt(int row, int col);
  bool isFull();
}

// domain/combat/capture_resolver.dart
class CaptureResolver {
  /// Returns placement result: which cells flipped, chain depth
  PlacementResult resolve(Board board, int cellIndex, GameCard card, PlayerSide placer);
}
```

### 4.2 Battle as Pure Function

```dart
// domain/combat/battle_simulator.dart
BattleState placeCard(BattleState state, int handIndex, int cellIndex) {
  // 1. remove card from hand
  // 2. place on board
  // 3. resolve captures (with chain)
  // 4. re-evaluate synergies (faction bonuses)
  // 5. apply boons (post-placement triggers)
  // 6. recalc score
  // 7. switch turn OR end battle
  return newState;
}
```

**Key principle:** `BattleState` is immutable. Every action returns a new state. This makes:

- Undo/replay trivial.
- AI simulation cheap (copy state, simulate, discard).
- Riverpod providers emit clean state transitions.
- Flame components react to `state diffs` for animations.

### 4.3 Synergy Engine

```dart
class SynergyEngine {
  /// Recalculate all active synergy modifiers on the board.
  /// Called after every placement/capture.
  BoardSynergy evaluate(Board board);
  // returns: per-card modifiers (e.g. +1 top edge), active synergy auras
}
```

Synergies are **recomputed, not accumulated** — avoids state drift. Each placement triggers full re-eval. Cheap on 3×3.

### 4.4 Boon System

```dart
// domain/boons/boon.dart
abstract class Boon {
  String get id;
  String get name;
  String get description;
  BoonRarity get rarity;

  /// Modify a card's effective values before capture comparison
  CardValues modifyValues(CardValues base, BoonContext ctx) => base;

  /// Trigger on specific events
  void onCapture(CaptureEvent e, BoonContext ctx) {}
  void onTurnStart(BoonContext ctx) {}
  void onChain(ChainEvent e, BoonContext ctx) {}
}
```

Boons are **event-driven**. `BoonContext` gives access to board, player state, and a `Mutator` to apply effects. Keeps domain pure.

### 4.5 AI

```dart
abstract class EnemyAI {
  EnemyMove chooseMove(BattleState state, Enemy enemy);
}

class HeuristicAI implements EnemyAI {
  // score each (card, cell) pair by capture count + chain potential + synergy
}
```

---

## 5. State Layer (Riverpod)

### 5.1 Provider Hierarchy

```mermaid
flowchart TD
    MetaProvider[metaProgressProvider] --> RunProvider[runProvider]
    RunProvider --> BattleProvider[battleProvider]
    RunProvider --> DeckProvider[deckProvider]
    RunProvider --> BoonProvider[boonProvider]
    BattleProvider --> BattleNotifier[BattleNotifier]
    BattleNotifier --> Domain[Domain: BattleSimulator]
    BattleNotifier --> FlameObs[Flame Components observe state]
```

```dart
// state/providers/battle_provider.dart
final battleProvider = StateNotifierProvider<BattleNotifier, BattleState?>((ref) {
  return BattleNotifier(ref);
});

class BattleNotifier extends StateNotifier<BattleState?> {
  void startBattle(Enemy enemy) { ... }
  void placeCard(int handIndex, int cellIndex) { ... }
  void useItem(int slot) { ... }
  void endTurn() { ... } // triggers AI move
}
```

### 5.2 State → Flame Bridge

Flame components do **not** hold game logic. They subscribe to state changes:

```dart
// presentation/flame/components/board_component.dart
class BoardComponent extends Component {
  void onStateChanged(BattleState prev, BattleState next) {
    // diff cells → animate only changed cards
    for (final change in diffBoard(prev.board, next.board)) {
      animateCardChange(change);
    }
  }
}
```

Flame game receives state via a `RiverpodComponent` bridge or by the `BattleScreen` passing state down on `ref.listen`.

---

## 6. Presentation Layer

### 6.1 Screen Flow

```mermaid
stateDiagram-v2
    [*] --> MainMenu
    MainMenu --> RunMap: New Run
    RunMap --> Battle: Select node
    Battle --> BoonReward: Win
    BoonReward --> RunMap: Choose boon
    Battle --> GameOver: Lose
    RunMap --> Shop: Shop node
    Shop --> RunMap
    GameOver --> MainMenu
```

### 6.2 Battle Screen Layout (Portrait)

```
┌─────────────────────────┐
│  HUD: Turn │ Score 5-4  │  ← Flutter overlay (top)
├─────────────────────────┤
│   Enemy Hand (hidden    │
│   card backs, count)    │  ← Flame
├─────────────────────────┤
│                         │
│      ┌───┬───┬───┐      │
│      │   │   │   │      │
│      ├───┼───┼───┤      │  ← Flame 3x3 board (centered)
│      │   │   │   │      │
│      ├───┼───┼───┤      │
│      │   │   │   │      │
│      └───┴───┴───┘      │
│                         │
├─────────────────────────┤
│ [Item1] [Item2] [Boons] │  ← Flutter overlay
├─────────────────────────┤
│  Player Hand: 5 cards   │  ← Flame, horizontally scrollable
│  [🃏][🃏][🃏][🃏][🃏]    │
└─────────────────────────┘
```

Board scaled to fill width minus margins. Cards in hand overlap fanned like a real hand.

### 6.3 Flutter vs Flame Division

| Element                           | Rendered by             | Why                                  |
| --------------------------------- | ----------------------- | ------------------------------------ |
| 3×3 board + cards on it           | Flame                   | Animations, effects, particles       |
| Player hand                       | Flame                   | Drag-to-place gesture, fan animation |
| HUD (score, turn)                 | Flutter overlay         | Text updates cheap, native widgets   |
| Menus, boon select, shop          | Flutter screens         | Form-heavy, scrollable, standard UI  |
| Run map                           | Flutter (CustomPainter) | Graph layout, tapping nodes          |
| Particles, screen shake, captures | Flame                   | Needs 60fps game loop                |
| Card previews in menus            | Flutter                 | Static, no game loop needed          |

### 6.4 Card Visual Design (Cartoonist, Hades 2-inspired)

- Rounded rectangle, thick dark outline (4px), gradient fill by faction color.
- Faction icon top-left, large art area center (placeholder = faction-colored geometric deity silhouette).
- Four directional values in corners, bold font, colored badge background.
- Rarity frame: common = thin, rare = silver border + subtle glow, legendary = gold border + animated shimmer.
- Owner tint: player cards warm glow, enemy cards cool/purple glow.
- Selected card: lift up + scale 1.1 + drop shadow.

Faction palette (Hades 2-ish saturated, high-contrast):

- Olympian: gold/sky blue
- Titan: dark teal/bronze
- Underworld: deep purple/ember orange
- Monster: dark red/charcoal
- Hero: white/silver/royal blue

---

## 7. Juice & Animation Strategy (Key Art Pillar)

This is the core differentiator. Everything must feel **responsive, bouncy, satisfying**.

### 7.1 Animation Techniques

| Event             | Effect                                                                                                            |
| ----------------- | ----------------------------------------------------------------------------------------------------------------- |
| Card placed       | Squash-stretch on landing, dust particle burst, soft thud SFX                                                     |
| Card captured     | Color flip animation (enemy→player tint), white flash, sparkle particles, "ding" pitched up per chain             |
| Chain capture     | Lightning/chain visual linking captured cards, screen shake scales with chain depth, combo counter popup ×2 ×3 ×4 |
| Synergy activates | Faction-colored aura pulses on affected cards, glow ring, ascending chord SFX                                     |
| Boon triggers     | Boon icon wiggles, gold particle stream, unique SFX per boon                                                      |
| Turn change       | Banner slide-in "YOUR TURN" / "ENEMY TURN", subtle camera nudge                                                   |
| Battle win        | Confetti, slow-mo zoom on board, victory chord, cards do celebratory bounce                                       |
| Battle loss       | Desaturate, red vignette, somber tone, board crumbles                                                             |
| Map node select   | Node scales up, path draws with light trail animation                                                             |
| Boon reward       | Cards float in stagger, hover bob, selection = punch-zoom + shine sweep                                           |

### 7.2 Implementation

- **Squash & stretch**: `ScaleEffect` with `Curves.easeOutBack` overshoot on placement.
- **Screen shake**: `CameraComponent` with noise-based offset, decay over 200-400ms. Intensity ∝ chain depth.
- **Particles**: `ParticleSystemComponent` with custom particle configs per event. Reused pools.
- **Hit-stop**: brief `game.paused = true` for 40-60ms on big captures (chain ≥3) — adds weight.
- **Combo popups**: `TextComponent` floating up + fading, easeOutCubic, scale punch on appear.
- **Card flip**: `RotateEffect` on Y-axis (3D-ish via `angle`), mid-flip swap texture.
- **Tweens**: Flame `EffectController` / `SequenceEffect` for multi-step animations.
- **Audio**: every visual event has SFX. Pitch-shift chain sounds (+1 semitone per chain). Music layers intensify by act.

### 7.3 Juice Budget

- Target 60fps. Particle caps per event. Pool all components.
- Animation durations kept short (80-300ms) to maintain game pace. Chain cascades max ~1.5s total.

---

## 8. Asset Pipeline

### 8.1 Placeholder Assets (Phase 1)

- Cards: **Flutter-drawn** via `Canvas` / `CustomPainter` — gradients, faction icons as vector paths, text values. No raster needed initially.
- Backgrounds: gradient + subtle parallax shapes.
- Particles: Flame `CircleParticle` / `SpriteParticle` with colored circles.
- This means **zero external art dependency** to get the game playable and juicy early.

### 8.2 Real Asset Swap (Later)

- `asset_paths.dart` centralizes all paths.
- Card art: PNG sprites, 2x density (`@2x`).
- Replace `CustomPainter` card rendering with `SpriteComponent` when art ready — no logic change.
- Sprite sheets via `flame_sprite_fusion` or manual atlas.
- Audio: `.mp3` SFX, `.ogg` music loops.

```
assets/
├── images/
│   ├── cards/
│   │   ├── olympians/
│   │   └── ...
│   ├── ui/
│   └── effects/
├── audio/
│   ├── sfx/
│   └── music/
└── fonts/
```

---

## 9. Content Data Schema

### 9.1 Card JSON

```json
{
  "id": "zeus_001",
  "name": "Zeus",
  "faction": "olympian",
  "rarity": "legendary",
  "values": { "top": 9, "right": 8, "bottom": 7, "left": 8 },
  "passive": {
    "id": "thunderbolt",
    "description": "Once per turn, Zeus ignores capture by any Titan card."
  }
}
```

### 9.2 Boon JSON

```json
{
  "id": "olympian_favor",
  "name": "Favor of Olympus",
  "rarity": "rare",
  "description": "Olympian cards gain +1 to their highest edge.",
  "type": "value_modifier",
  "params": { "faction": "olympian", "boost": 1, "target": "highest" }
}
```

### 9.3 Enemy JSON

```json
{
  "id": "cerberus_pack",
  "name": "Cerberus Pack",
  "faction": "underworld",
  "ai": "aggressive",
  "deck": ["hound_001", "hound_002", "cerberus_001", "shade_001", "shade_002"]
}
```

---

## 10. Testing Strategy

| Layer        | Test Type              | Coverage                                                           |
| ------------ | ---------------------- | ------------------------------------------------------------------ |
| Domain       | Unit tests             | 100% — capture rules, chain logic, synergy, boon effects, AI moves |
| State        | Unit tests             | Notifier state transitions                                         |
| Presentation | Widget tests (Flutter) | Screen navigation, HUD                                             |
| Balance      | Simulation tests       | Run 1000 auto-battles, check win rates, detect degenerate combos   |

Domain layer purity enables fast headless simulation — critical for balancing a combo-driven game.

---

## 11. Implementation Phases

### Phase 1 — Project Foundation

- `flutter create`, add Flame, Riverpod, go_router deps
- Folder structure scaffold
- Theme, constants, asset paths
- Main menu → battle screen routing (empty)
- Basic `FlameGame` hosted in `BattleScreen`

### Phase 2 — Domain Layer (Pure Dart)

- `GameCard`, `Faction`, `Board`, `BoardCell`
- `CaptureResolver` — basic 4-direction capture
- `BattleState` + `battleSimulator.placeCard()` (no chain yet)
- Unit tests: capture rules pass

### Phase 3 — Chain Combos + Synergy

- Chain capture algorithm
- `SynergyEngine` — all 5 faction synergies
- `ComboCalculator` — multiplier
- Unit tests: chains, synergies

### Phase 4 — State Layer

- `BattleNotifier`, `RunNotifier`
- `battleProvider`, `runProvider`
- Wire domain into notifiers
- Simple AI (heuristic)

### Phase 5 — Flame Rendering (No Juice Yet)

- `BoardComponent`, `CellComponent`, `CardComponent`
- Render board state from `BattleState`
- Player hand fanned layout
- Tap card → tap cell → place (basic interaction)
- Enemy hand card backs

### Phase 6 — Basic UI Overlays

- HUD: turn, score, item buttons
- Boon icons row
- Card preview on tap
- Battle end → simple result

### Phase 7 — Juice Layer 1 (Core Feel)

- Card placement: squash-stretch, dust particles, SFX
- Capture: flip animation, flash, sparkles
- Screen shake on capture
- Combo popups
- Turn banners
- Audio manager + SFX

### Phase 8 — Juice Layer 2 (Advanced)

- Chain lightning visual
- Synergy aura effects
- Hit-stop on big chains
- Win/loss sequences
- Card rarity shimmer (legendary)

### Phase 9 — Run/Progression

- `RunMap` graph generation
- Run map screen (CustomPainter branching paths)
- Node types: battle, elite, shop, mystery, rest
- Boon reward screen (choose 1 of 3)
- Shop screen
- Deck management (add/remove cards mid-run)

### Phase 10 — Content Population

- Card pool: ~10 cards per faction (50 total MVP)
- Boon pool: ~20 boons
- Items: ~8 items
- Enemy pool: ~15 enemies + 3 bosses
- Balance pass via simulation tests

### Phase 11 — Meta Progression + Persistence

- `MetaProgress`: unlocks, stats
- Save/load run state
- Unlock new cards/boons by reaching milestones

### Phase 12 — Polish Pass

- Tutorial / first-run onboarding
- Settings (audio, haptics)
- Difficulty modes
- Performance optimization
- Real art swap-in pipeline test

---

## 12. Key Risks & Mitigations

| Risk                                                         | Mitigation                                                                |
| ------------------------------------------------------------ | ------------------------------------------------------------------------- |
| Combo/synergy balance explosion (degenerate infinite chains) | Simulation tests, hard cap chain depth at 5, combo multiplier capped      |
| Flame + Riverpod state sync complexity                       | State is single source of truth; Flame observes, never mutates            |
| Mobile performance with heavy particles                      | Particle pooling, cap counts, profile on low-end Android early            |
| Scope creep (too many factions/boons)                        | MVP: 3 factions first, add others after core loop validated               |
| Pure-architecture temptation to over-engineer                | Start with flat models, add abstraction only when second use-case appears |

---

## 13. MVP Scope (First Playable Vertical Slice)

To validate the fun fast:

- 3 factions (Olympian, Underworld, Monster)
- 15 cards (5 per faction)
- 5 boons
- 1 act, 4 nodes, 1 boss
- Basic chain + 1 synergy per faction
- Core juice (placement, capture, screen shake, combo popup)
- No shop/mystery yet (battle → boon → next battle → boss)

Validate this loop feels good, then expand.
