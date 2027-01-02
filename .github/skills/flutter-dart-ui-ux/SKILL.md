---
name: flutter-dart-ui-ux
description: Designs and improves Flutter screens as a coherent visual experience rather than a collection of widgets - preserve Jesselicious identity, establish hierarchy and task flow, reuse the theme and UI kit, plan responsive states and feedback, and finish with focused visual validation. Use when creating or redesigning a Flutter screen, improving a weak or generic-looking UI, interpreting a mockup, choosing layout density and visual emphasis, polishing components, or asking how to make the app feel more intentional.
---

# Flutter UI/UX design and polish

Design the screen before decorating it. A good UI makes the user's next action obvious, keeps
the information hierarchy stable across states and sizes, and feels unmistakably part of this app.
This skill owns the **screen-level design decision**. The focused `flutter-dart-*` skills own its
correct implementation.

This is Jesselicious, not a stock Material showcase. Reuse the existing Nunito typography,
magenta/teal/lavender palette, outlined and shadowed card language, compact controls, edge-to-edge
surfaces, and purposeful motion. Extend that identity only when the product need is clear; do not
replace it with generic gradients, oversized cards, or a different component vocabulary.

## Start with the implementation that exists

Before proposing pixels, inspect:

1. The screen's callers and the route it is reached from.
2. The current `AppTheme`, `GymColors`, and shared widgets in `lib/widgets/ui_kit.dart`.
3. Nearby screens that solve a similar problem.
4. Loading, empty, error, disabled, selection, active-session, and permission states.
5. The real data and longest localized labels, not placeholder English.
6. The narrow phone, large phone, desktop, and watch surfaces where applicable.

Follow the architecture of the file being changed. A visual-improvement task is not permission to
migrate the app between state-management or navigation frameworks. Reuse the current `fit` state
and shell where that is the established implementation; apply the state and routing skills only
when a task actually changes those concerns.

## Design workflow

Complete the phases in order, but keep the output proportional to the task. A one-card polish pass
does not need a diagram; a new screen does.

### 1. Define the user outcome

Write one sentence describing what the user should understand or accomplish. Then identify:

- The primary action.
- The next-most-important action.
- What can be learned from the screen without interacting.
- What must be confirmed before the screen is useful.
- What should be secondary, deferred, or removed.

If a screen has more than one visually dominant action, choose one unless the actions are genuinely
parallel peers. Priority is expressed through placement, contrast, wording, and space - not by
making every control colorful.

### 2. Establish hierarchy and scanning order

Decide the scan path in this order:

1. Screen context or title.
2. Current state and the most important value.
3. Primary action or current task.
4. Supporting data, grouped by meaning.
5. Secondary actions and advanced detail.

Group by task instead of by data source. Avoid a vertical collection of unrelated cards merely
because the cards share a size. A dense training workflow may be compact; a recovery or onboarding
screen may breathe. Choose density from the user's frequency and urgency, not from a fixed spacing
formula.

Use the product's existing type roles and weights. Do not create emphasis by adding a new font,
random font size, all caps, or color when hierarchy can be expressed with the existing roles.

### 3. Reuse, then extend

Before making a new widget:

- Search `lib/widgets/ui_kit.dart` for a reusable card, header, button, pill, sheet, field, or
  feedback component.
- Compare nearby feature screens for the same interaction pattern.
- Check whether a Material component can be themed once in `AppTheme` instead of patched repeatedly.
- Extract a new shared widget only when its behavior and visual role repeat.

Style new UI through `GymColors`, `AppTheme`, and shared component themes. Raw color, radius,
duration, and type values belong in the design system rather than feature widgets. If the app's
current value is not yet tokenized, create the smallest coherent token or theme extension and
migrate the touched surface consistently; do not add another isolated override.

### 4. Compose the responsive layout

Start with the narrowest supported surface. Let content determine height and wrap. Then adapt the
composition for wider constraints:

- Preserve the same information and action priority.
- Promote supporting information into a secondary column only when the layout remains easy to scan.
- Change navigation affordance at the shell, not independently on every screen.
- Cap readable content width on desktop.
- Keep bottom sheets and action bars above keyboard and system insets.
- Design landscape and large-text layouts deliberately; never rely on an orientation lock or a
  truncation hack.

`flutter-dart-adaptive-layout` owns breakpoint and window-size rules. This skill decides which
content belongs in each region and whether the wider layout earns an extra pane.

### 5. Specify every meaningful state

A screen is not done when the happy path looks good. Design:

| State | Visual contract |
|---|---|
| Loading | Preserve the final layout where possible; avoid a full-screen spinner that erases context |
| Empty | Explain what belongs here and give the next useful action |
| Error | State what failed and offer a concrete retry, edit, or recovery path |
| Disabled | Explain why when the reason is not obvious; do not rely on opacity alone |
| Selected / active | Use shape, position, label, and motion as well as color |
| Partial / pending | Keep committed data visible while work is in progress |
| Success | Confirm the completed action without blocking the next task |

Route feedback choices through `flutter-dart-ui-states-and-feedback`. Do not invent a snackbar,
dialog, or inline error independently of the rest of the app.

### 6. Add interaction feedback selectively

Motion must communicate:

- A press registered.
- A committed state changed.
- Navigation direction or spatial continuity.
- The source or destination of a sheet, selection, or progress update.

Do not animate decoration merely to prove animation is present. Use the app's existing motion
language and `flutter-dart-motion-and-haptics` for timing, interruption, haptics, and reduced
motion. A reduced-motion version must reach the same end state immediately.

### 7. Validate the assembled experience

Review the screen as a whole, not as a set of isolated components:

- Is the primary action obvious in the first scan?
- Can the user explain the screen's current state from one glance?
- Do repeated cards and controls use one coherent rhythm?
- Does the visual treatment match the importance of the content?
- Are spacing, radius, weight, and border choices consistent with nearby screens?
- Does the screen remain legible with long localized copy and largest text scale?
- Do the same theme, control, and motion feel correct in light, dark, and AMOLED modes?
- Can loading, failure, empty, and success be understood without reading the code?

Then use the focused validation skills. `flutter-dart-widget-golden-and-a11y-testing` verifies
layout evidence; `flutter-dart-design-review` owns the final release-quality visual pass.

## Screen design brief

For a non-trivial screen, record a short brief before implementing:

```text
Outcome:
Primary action:
Information order:
Existing patterns to reuse:
New component, if any:
Responsive change:
States to cover:
Feedback/motion moment:
Identity constraints:
Validation matrix:
```

The brief is a decision tool, not a design document that blocks iteration. Keep it with the
task's working notes unless the project normally tracks design decisions in a repository file.

## Jesselicious visual heuristics

These are tie-breakers, not substitutes for content hierarchy:

- **Start from the product's existing kit.** A new screen should look related to Home, Progress,
  Routines, and the shared sheets before it looks original.
- **Use one or two accent moments per screen.** The primary magenta action and teal/diagnostic data
  should not compete with every icon and card.
- **Make borders and shadows do one job.** Use the established outlined/neo-card treatment for
  grouping or elevation, not as decoration on every nested surface.
- **Prefer strong alignment to extra containers.** Nested cards, repeated wrappers, and arbitrary
  separators usually indicate weak grouping.
- **Keep workout controls thumb-reachable.** Live-session and high-frequency actions need generous
  targets and stable positions, especially when data updates.
- **Protect information under motion.** A changing workout value remains readable; animation should
  not temporarily replace or obscure it.
- **Use imagery purposefully.** Exercise media, badges, and artwork should help recognition or
  motivation, not consume the space needed for the current task.
- **Do not ship a generic reference.** A mockup can establish layout and hierarchy, but its colors,
  fonts, radii, and motion must be reconciled with Jesselicious's existing design system.

## Anti-patterns

- Starting with a gradient, glass effect, or animation before defining the user outcome.
- Copying a web dashboard into a one-handed mobile workflow.
- Giving cards, labels, and actions equal visual weight.
- Adding new raw colors, radii, font sizes, or shadows directly in a screen.
- Hiding overflow with smaller text, ellipsis, fixed height, or a clamped text scaler.
- Treating loading, error, empty, and disabled states as follow-up work.
- Building a second version of an existing `ui_kit.dart` component.
- Using motion or color as the only indication of state.
- Adding `Hero`, shimmer, confetti, or haptics because they are fashionable rather than meaningful.
- Turning a UI polish task into a state-management, routing, or architecture rewrite.

## Definition of done

- [ ] The user outcome and visual priority are explicit.
- [ ] Existing screens, `AppTheme`, `GymColors`, and `ui_kit.dart` were searched before new UI was
      introduced.
- [ ] New component behavior has been extracted at the correct scope; no duplicate kit primitive
      or one-off screen-specific theme exists.
- [ ] The composition works at narrow and wide constraints, with long copy, keyboard insets,
      system areas, and largest supported text scale.
- [ ] Loading, empty, error, disabled, selected, pending, and success states are designed as needed.
- [ ] The primary action, feedback, and motion are purposeful; the same end state is reachable with
      reduced motion.
- [ ] Light, dark, and AMOLED variants preserve hierarchy and Jesselicious identity.
- [ ] Accessibility, adaptive-layout, performance, and golden/a11y requirements from their
      specialized skills are satisfied.
- [ ] `flutter analyze` and focused widget/golden tests pass for the changed UI.

## Related skills

- `flutter-dart-design-system-structure` - where visual tokens, themes, typography, and motion
  values are owned.
- `flutter-dart-widget-composition` - how the designed hierarchy becomes small, reusable,
  performant widget classes.
- `flutter-dart-adaptive-layout` - constraint-based layout, breakpoints, and multi-pane behavior.
- `flutter-dart-ui-states-and-feedback` - loading, empty, error, recovery, and transient feedback.
- `flutter-dart-motion-and-haptics` - meaningful animation and tactile feedback.
- `flutter-dart-accessibility-as-code` - semantics, contrast, target size, text scaling, and
  non-color state.
- `flutter-dart-widget-golden-and-a11y-testing` - visual regression and responsive/a11y evidence.
- `flutter-dart-design-review` - the final end-of-build visual and on-device release review.

## Origin and adaptation

Adapted from the MIT-licensed `flutter-ui-ux` skill in
<https://github.com/ajianaz/skills-collection>. Its broad workflow was retained and narrowed to
Jesselicious's existing theme, component kit, accessibility floors, and focused Flutter skills.
Conflicting generic Material examples and inaccurate accessibility/API examples were omitted.
