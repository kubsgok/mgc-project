# Pet Animation

Place your `pet.riv` file here.

## Rive State Machine Requirements

The Rive file must have:
- **State machine name:** `PetStateMachine`
- **Number input:** `healthLevel` (drives state transitions)
  - >= 70 → happy idle animation
  - 40–69 → sad animation
  - < 40 → sick animation
- **Trigger input:** `happyTrigger` (fires happy burst animation on dose taken)

## Placeholder

Until `pet.riv` is available, the app renders an emoji placeholder with
`AnimatedSwitcher` transitions. The Rive widget is loaded with a try/catch
so the app will not crash without the asset.
