# My Talking Pet - Game Analysis and Implementation Roadmap

## 1. Existing Project Assessment

The repository is a newly generated Flutter application with no game implementation.

- Flutter: 3.50.1
- Dart: 3.14.0
- Current dependencies: `material_ui`, `cupertino_icons`
- Current entry point: a generic counter demo in `lib/main.dart`
- Test suite: a generic counter smoke test in `test/widget_test.dart`
- Android: no microphone permission currently declared
- iOS: no microphone usage description currently declared
- Persistence, state management, audio, particles, and game engines are not yet installed
- Baseline `flutter analyze`: no issues found

The project should replace the counter demo rather than extend it. The implementation will use an original orange-and-teal pet named **Pip**, rendered procedurally with Flutter widgets and `CustomPainter`. Pip is a stylized, full-body cartoon cat with a 3D-like soft shaded appearance. No original game's source code, artwork, brand, sound, or logo will be used.

## Implementation Status

The following increments are implemented in the current workspace:

- Phase 1: Riverpod, SharedPreferences, modular folders, app theme, and pet snapshot persistence
- Phase 2: Procedural full-body Pip renderer with idle, blink, ear, tail, jump, walk, talk, eat, sleep, laugh, cry, bathe, yawn, and celebration states
- Phase 3: Responsive room shell, four need bars, coin header, pet interaction area, and quick-care navigation
- Phase 4: Active/offline need decay, 24-hour offline cap, lifecycle pause/resume handling, and clamped care updates
- Phase 5: Microphone permission integration, 8-second recording limit, local playback, faster playback, and mouth-animation synchronization
- Phase 6 core: Feed, sleep, bath, and bathroom actions update real persisted needs and character state
- Phase 7: Coins, experience, levels, daily claims, shop purchases, and persisted economy state
- Phase 8: Toy Dash runner, Color Catch arcade, Pip Reflex, mini-game hub, restart flows, and economy rewards
- Drag feeding: refrigerator-style bottom sheet with three draggable foods and a real Pip drop target
- Bathing: interactive scrub progress, bubbles, cleanliness completion, coins, and experience
- Achievements: persisted gameplay counters for feeding, sleeping, bathing, mini-games, and talking
- Customization: owned/equipped shop items persist and alter Pip's collar/accent appearance

The remaining work is a final device-build/performance validation pass and platform-device testing.

## 2. Product Vision

Pip is a responsive virtual companion whose day unfolds across a colorful room. The main loop is:

1. Observe the pet's four needs.
2. Interact through tapping, dragging, talking, feeding, sleeping, bathing, or playing.
3. Receive visible reactions, coins, experience, and achievements.
4. Use rewards in the shop or customization system.
5. Complete mini-games for additional progression.
6. Return later; needs persist and decrease correctly while the app is closed.

The first priority is a convincing central character. Rooms and menus support the character rather than competing with it.

## 3. Major Gameplay Mechanics

### 3.1 Virtual Pet Personality

Pip has a calm, playful personality expressed through:

- Autonomous idle breathing and blinking.
- Looking toward touches.
- Ear and tail movement.
- Jumping, walking, laughing, crying, eating, sleeping, and talking actions.
- Random idle actions with no aggressive or disruptive behavior.
- Expressions selected by needs and recent events.

State precedence prevents conflicting expressions:

1. Sleeping
2. Bathing or bathroom
3. Eating or talking
4. Crying when a critical need is low
5. Worried or tired for a low need
6. Happy, neutral, or playful idle

### 3.2 Touch Interactions

- A tap on the head triggers laughter or a happy reaction.
- A tap on the body triggers an eye/ear look and happiness gain.
- A repeated-tap sequence triggers a brief petting or giggle animation.
- Dragging an item near Pip starts feeding or bathing feedback.
- Dragging outside valid targets snaps the item back.
- Long press is reserved for contextual actions, never for essential controls.
- Tapping needs bars opens the corresponding room or action sheet.

Haptic feedback may be used for taps and successful actions, with fallback when unavailable.

### 3.3 Talking and Voice Repetition

Flow:

1. Player taps the microphone button.
2. The app requests runtime microphone permission.
3. Recording starts for at most 8 seconds.
4. A visible timer, pulse, and cancel action display recording status.
5. Releasing or reaching the limit stops recording.
6. The app saves the recording locally in temporary storage.
7. The pet enters talking state.
8. Audio plays back with a platform-supported pitch shift or visibly controlled playback setting.
9. The mouth opens from an amplitude callback or bounded playback timer.
10. On completion, Pip returns to idle and the recording is deleted or retained only when needed.

Error states include denied permission, unavailable microphone, record failure, empty capture, unsupported pitch processing, and playback failure. Every error is shown in plain language and provides a retry or settings action.

### 3.4 Feeding

Flow:

1. Tap the refrigerator or feed action.
2. Open a bottom sheet containing original food cards.
3. Drag a food item toward Pip.
4. Validate distance and drop target.
5. Play a 1-3 second eating sequence.
6. Add hunger and a small happiness increase.
7. Award coins/experience according to the food and daily activity rules.
8. Deduct or mark the item as consumed.

Example foods:

- Berry cup: high availability, moderate hunger increase
- Fish sandwich: higher hunger increase
- Rainbow bowl: lower hunger cost and higher happiness
- Crunch bites: strong hunger increase with a hygiene penalty

Inventory and catalog data must be separate. Coin purchases update inventory atomically with persistence.

### 3.5 Sleeping

Flow:

1. Enter the sleep action or bedroom state.
2. Dim the room lights.
3. Pip yawns and walks or moves to the bed.
4. Sleeping state begins.
5. Energy regenerates over time while the app is active.
6. Hunger, hygiene, and happiness evolve at lower rates.
7. The player can tap Wake.
8. Pip stretches and returns to idle.

The system also supports a manual nap. Offline elapsed time is simulated at a bounded recovery rate so that reopening cannot grant excessive stats.

### 3.6 Bathroom

Flow:

1. Player selects the bathroom room/action.
2. Pip enters the bathroom state.
3. A family-friendly toilet interaction is represented abstractly with a screen transition, stool/chime feedback, and no explicit imagery.
4. Hygiene receives a modest increase and happiness receives a small satisfaction response.
5. Optional cleaning prompts are offered if dirt remains.

Bathroom actions are available after a cooldown and award experience only once per valid action.

### 3.7 Bathing

Flow:

1. Tap shower or enter bathroom.
2. Start bath mode.
3. Drag soap across Pip or tap the washing area.
4. Spawn bounded bubble and water particle effects.
5. Dirt meter decreases as valid interactions occur.
6. Rinse state activates.
7. Cleanliness rises to 100, with happiness and a coin reward on completion.

Bathing must require actual interaction, not a fake completion timer.

### 3.8 Pet Status

All needs use doubles internally and serialize as integers or normalized doubles:

- Hunger: 0-100
- Energy: 0-100
- Hygiene: 0-100
- Happiness: 0-100

At startup, elapsed offline time is calculated from the last persisted timestamp. During active use, a periodic ticker updates needs. Suggested decay before tuning:

- Hunger: -0.5 per hour
- Energy: -0.8 per hour while awake
- Hygiene: -0.35 per hour
- Happiness: -0.25 per hour

Sleeping reverses energy at a moderate rate while reducing Hunger and Hygiene at slower rates. Low needs clamp to 0 and apply expression modifiers. Values above 100 are clamped.

### 3.9 Economy and Progression

Coins are earned only from gameplay actions:

- Mini-games
- Feeding completed/varied actions
- Bath completion
- Achievement milestones
- Daily rewards
- Level milestones

Experience comes from valid gameplay actions. Level is derived from cumulative experience or a small level table. Level thresholds are data-driven.

Daily reward:

- One claim per local calendar day
- Seven-day streak sequence
- Missed calendar day resets the streak
- Offline/local clock changes must not create extra claims
- Persistence stores the last claimed date and streak

The shop contains consumables and cosmetics with ids, prices, unlock level, inventory, and equipped state. Purchases validate coins and requirements before committing.

### 3.10 Achievements

Examples:

- First Meal
- Clean Companion
- Rested Pet
- Talkative
- Three Mini-Games
- Seven-Day Return
- Level 5
- 500 Coins Earned

Achievement progress is event-driven and persisted. Claimed rewards are never granted again.

### 3.11 Customization

- Color palettes
- Hats
- Glasses
- Collars
- Room themes
- Furnishings

The character renderer consumes a `PetAppearance` model and draws selected accessories procedurally or from licensed/generated assets. Items should not alter physical collision geometry.

### 3.12 Room Decoration

The decoration state contains placed item ids and normalized x/y positions. Phase one provides a few decorable spots, a buy action, and visual placement. Later phases allow rotation and persistence. All coordinates are relative to the room, keeping layout responsive.

## 4. Mini-Games

### 4.1 Endless Runner

- Pip runs through an original toy-themed course.
- The player swipes or taps to jump.
- Obstacles and coins spawn from a deterministic configuration.
- Score increases by distance and collected pickups.
- Collision ends the run.
- Restart and return actions are immediate.
- Reward: capped coins and experience based on score and run completion.

Dedicated `GameWidget`/Flame code is appropriate for this mode.

### 4.2 Simple Arcade Game

A "catch the falling treats" arcade mode:

- Pip moves left/right using drag or on-screen controls.
- Treats fall while obstacles descend.
- Catching rewards points and time bonuses.
- Hitting an obstacle reduces lives.
- Score, lives, and end state are explicit.
- Reward is based on final score.

### 4.3 Reflex Tapping Challenge

- Targets appear for a short lifetime.
- Tapping targets adds score and combo.
- Misses reduce a timer or score.
- The mode lasts 20-30 seconds.
- Restart and main-menu actions are available.
- Reward follows a capped score table.

## 5. Interaction and User-Flow Specifications

### Main Screen

- Top-left: level, experience bar
- Top-right: coin balance
- Upper-middle or compact horizontal status cards
- Character occupies approximately 45-55% of usable portrait height
- Bottom navigation: Room, Feed, Talk, Sleep, Shop
- Room-specific action buttons remain discoverable
- Soft modal sheets are preferred for quick actions

### Navigation States

The app uses a main shell with indexed room navigation:

- Main room
- Feeding/refrigerator
- Bathroom
- Sleeping/night room
- Talking
- Shop/customization
- Mini-games
- Achievements/settings

Each feature owns a route and returns the player to the main shell. The character should remain mounted or cache its current animation context where appropriate to avoid visible resets.

### State Transitions

```text
AppStart
  -> splash/bootstrap
  -> load persisted snapshot
  -> apply offline decay/recovery
  -> MainRoom

MainRoom
  -> FeedSheet
  -> Bathroom
  -> Sleeping
  -> Talking
  -> Shop
  -> MiniGames

Sleep
  -> Sleeping -> Wake -> MainRoom

Bath
  -> Bathing -> CleanTransition -> MainRoom

MiniGame
  -> Playing -> Results -> Playing | MainRoom

Talking
  -> PermissionPrompt -> Recording -> Processing/Playback -> Idle
  -> PermissionDenied/Error -> TalkingInfo
```

Invalid or repeated actions are guarded. If a modal is open, the underlying character ignores unrelated input.

## 6. Character Animation System

Pip is a layered, procedural Flutter character. Rendering separates:

- Rig/body geometry
- Appearance colors and accessories
- Animation state
- Reaction evaluation
- Particle/effect overlays

Suggested `PetAnimationController` actions:

- `idle`
- `blink`
- `breathe`
- `look`
- `pet`
- `laugh`
- `cry`
- `jump`
- `walk`
- `eat`
- `sleep`
- `talk`
- `bathe`
- `yawn`
- `celebrate`

The system uses short `AnimationController`s and `TickerProviderStateMixin` or centralized animation providers. Talking mouth amplitude is updated by playback progress. Lower-priority idle loops are canceled or reused instead of creating new controllers.

Rendering performance:

- One character repaint boundary
- Repaint only changing animated parts
- No setState around the whole screen
- Pre-cache static room elements
- Cap particles
- Use `RepaintBoundary` around character and effects
- Keep one active ticker in the main animation controller where possible

## 7. Data Models

Core models:

```dart
class PetSnapshot {
  final String petId;
  final String name;
  final double hunger;
  final double energy;
  final double hygiene;
  final double happiness;
  final DateTime lastUpdatedAt;
  final PetAppearance appearance;
}

class PetAppearance {
  final String furPaletteId;
  final String hatId;
  final String collarId;
  final String glassesId;
}

class EconomySnapshot {
  final int coins;
  final int experience;
  final int level;
  final List<String> ownedItemIds;
  final String equippedHat;
  final String equippedCollar;
}

class DailyRewardSnapshot {
  final String lastClaimDate;
  final int streak;
}

class AchievementProgress {
  final String id;
  final int progress;
  final int target;
  final bool claimed;
}

class MiniGameResult {
  final String gameId;
  final int score;
  final int coinsEarned;
  final int experienceEarned;
  final DateTime playedAt;
}
```

Additional models: `FoodItem`, `ShopItem`, `InventoryEntry`, `RoomLayout`, `PlacedDecoration`, `AudioSession`, and `GameSession`.

JSON serialization should be explicit and versioned. An unknown/missing persisted field must use validated defaults.

## 8. Persistence and Offline Behavior

Phase one uses Hive or SharedPreferences. Hive is preferred for typed records and future binary growth; SharedPreferences is acceptable for small settings. The implementation may begin with SharedPreferences and migrate later, but the architecture should isolate storage behind a repository.

Persistence rules:

- Save needs and economy after actions and at lifecycle pause
- Save periodically while active to limit data loss
- Recalculate elapsed offline time after restore
- Cap offline simulation
- Persist the last save timestamp
- Write action transactions atomically
- Store schema version
- Catch and report corrupt state with validated defaults

App lifecycle:

- `inactive/paused`: flush snapshot
- `resumed`: apply elapsed-time simulation and refresh animations
- `detached`: flush snapshot

No network dependency is required for gameplay.

## 9. Architecture

```text
lib/
  core/
    constants/
    theme/
    services/
  features/
    pet/
      models/
      providers/
      services/
      widgets/
      animations/
    talking/
    feeding/
    sleeping/
    bathroom/
    bathing/
    economy/
      shop/
      achievements/
      daily_rewards/
    customization/
    rooms/
    minigames/
      runner/
      arcade/
      reflex/
  shared/
    models/
    widgets/
  main.dart
```

### State Management

Riverpod owns application state:

- `petProvider`
- `economyProvider`
- `achievementProvider`
- `dailyRewardProvider`
- `roomProvider`
- `audioProvider`
- `shopProvider`
- `miniGameSessionProvider`

Pure domain services compute offline decay, purchases, rewards, level thresholds, and stat effects. Widgets subscribe only to the smallest needed provider. Providers do not hold rendering controller state.

### Separation of Responsibilities

- Models: immutable data and JSON conversion
- Providers: state orchestration
- Services: persistence, lifecycle, audio, economy rules
- Repositories: storage access
- Widgets: interaction and composition
- Character/animation: rendering and rig state
- Flame: only dedicated mini-games

## 10. Audio and Platform Integration

Potential dependencies:

- `flutter_riverpod`
- `hive_flutter` or `shared_preferences`
- `record`
- `permission_handler`
- `audioplayers`
- `flame`
- `haptic_feedback` only if a suitable maintained package is selected

Package choices must be confirmed against current stable SDK compatibility before implementation.

Android:

- `RECORD_AUDIO`
- `FOREGROUND_SERVICE` only if later required by a real playback/recording service; not required initially
- A release path must not accidentally include proprietary package assets

iOS:

- `NSMicrophoneUsageDescription`

Audio lifecycle:

- Stop playback before recording
- Dispose recorders and players
- Release temporary files
- Handle interruptions and app pause

Pitch modification may use platform-native supported settings or an offline DSP library. The MVP must not claim voice modification if the package only offers playback speed without pitch preservation.

## 11. UI/UX and Visual System

Visual direction:

- Warm cream room backgrounds
- Teal, coral, marigold, and sky accent colors
- Rounded 24 px cards
- Soft shadows with limited opacity
- Friendly high-contrast typography
- Legible status colors
- Reduced-motion mode
- Minimum 44 px touch targets

Avoid turning the app into a generic dashboard. Status bars and action cards frame the character, and room objects provide contextual affordances.

The animated character uses:

- Soft 3D-like shading
- Original palette and silhouette
- Large eyes and brows
- Ear and tail articulation
- A clear mouth shape
- Rounded paws and expressive facial features

## 12. Testing Strategy

Unit tests:

- Need decay and offline recovery
- Clamp behavior
- Feed/bath/sleep stat effects
- Coin and experience transactions
- Level thresholds
- Daily reward streak/claim rules
- Achievement increments
- Purchase validation
- JSON migration and corrupt fallback

Widget tests:

- Main room renders status and character
- Feed selection and drop
- Sleep/wake state
- Shop purchase
- Daily reward claim
- Permission/error UI

Integration tests:

- App restart preserves state
- Lifecycle pause/resume applies elapsed time
- Mini-game score/reward flow
- Audio permission and recording only on supported platforms

Minimum gameplay test scenarios:

- Offline hunger remains within expected bounds
- A purchase never makes coins negative
- Rewards are granted once
- Conflicting animation states do not accumulate
- Room resizing works in portrait and common tablet sizes
- App can run without network access

## 13. Implementation Roadmap

### Phase 1: Research and Architecture

Deliverables:

- This document
- Modular folder structure
- Package manifest
- Provider and repository boundaries
- Platform permission configuration

Exit criteria:

- Architecture approved
- Baseline project runs
- `flutter analyze` passes

### Phase 2: Character Creation and Animation

Deliverables:

- Original procedural Pip renderer
- Full-body rig
- Idle breath, blink, ear, tail, jump, walk, look, talk, eat, sleep, laugh, cry, and celebrate actions
- Centralized animation state machine

Exit criteria:

- Character is programmatically animated
- Actions can be triggered and interrupted safely
- No static character asset substitutes for animation

### Phase 3: Main Room and Interaction

Deliverables:

- Responsive room
- Navigation shell
- Touch reactions
- Status indicators
- Top economy header
- Bottom action navigation

Exit criteria:

- Character remains central
- Rooms are reachable
- No fake buttons

### Phase 4: Needs and Lifecycle

Deliverables:

- Four-stat model
- Active decay
- Offline simulation
- Lifecycle persistence
- Expression selection

Exit criteria:

- Restart/pause/resume behavior passes tests
- Need values and timestamps remain valid

### Phase 5: Talking and Voice Effects

Deliverables:

- Permission flow
- Recording limits
- Pitch-shifted/local playback
- Mouth amplitude animation
- Error/retry handling

Exit criteria:

- 8-second max recording
- Playback cleans resources
- Talking state is testable and responsive

### Phase 6: Feeding, Sleeping, Bathroom, and Bathing

Deliverables:

- Drag-and-drop feeding
- Food catalog and inventory
- Bedroom and sleep/wake flow
- Abstract bathroom action
- Interactive shower and particles

Exit criteria:

- Each action changes real state
- Rewards and cooldowns are persisted

### Phase 7: Economy and Progression

Deliverables:

- Coins, experience, levels
- Daily reward
- Achievements
- Shop
- Cosmetics
- Room decoration

Exit criteria:

- Every reward comes from a gameplay source
- Purchases are transactional

### Phase 8: Mini-Games

Deliverables:

- Runner
- Catch arcade
- Reflex challenge
- Own interfaces, score loops, results, restart, reward caps

Exit criteria:

- Three completed games run offline
- Results persist and reward once

### Phase 9: Testing and Optimization

Deliverables:

- Test suite
- 60 FPS profiling
- Reduced rebuild and particle tuning
- Platform permission verification
- App lifecycle hardening

Exit criteria:

- Analyzer passes
- Focused tests pass
- Android/iOS builds succeed
- Main loop runs offline

## 14. Definition of Complete

The project is complete only when:

1. Pip is animated procedurally and remains the visual center.
2. All four needs evolve, react, and persist offline.
3. Feeding, sleeping, bathroom, bathing, and talking are real interactions.
4. Voice recording and pitch-altered playback work on supported devices.
5. Shop, economy, achievements, and progression are transactional.
6. Three mini-games have scores, restarts, and gameplay rewards.
7. Customization and decoration work across restarts.
8. The app is usable on portrait phones and common tablet sizes.
9. Original assets and branding avoid proprietary copies.
10. Analysis, tests, and Android/iOS builds pass.
