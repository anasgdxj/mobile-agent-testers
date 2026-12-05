# Brief: deep test of Athkar Muslim floating overlays

Read `AGENT_BRIEF.md` first. Its screenshot-after-every-action rule, Android controls, reporting format and safety rules apply.

## Mission

Test the installed Android app `com.anasgdxj.athkar` as a real Arabic-speaking user. This is a focused exploratory QA run for the floating Athkar feature, not a visual-design review based on assumptions. Use only what is actually visible and tappable on the emulator. Do not claim that an OS-level behavior works unless you personally observe it.

The main goal is to determine whether the floating Athkar experience is understandable, attractive, stable and usable over other apps.

## Required journey

1. Launch the app and complete onboarding only as needed. Record any confusing permission explanation.
2. Find the floating Athkar / رفيق الذكر feature.
3. Enable the Android "Display over other apps" permission if the app requests it. Return to the app and verify the permission state.
4. Enable the floating feature and start a manual preview.
5. Confirm that the selected style is actually visible before opening its expanded controls. A preview that immediately becomes a generic panel is a bug.
6. Open the style gallery. Inspect every style that can be reached. Test all 30 styles if the UI makes this possible within the action budget. For each one, record:
   - style name/number and group
   - whether the preview appears
   - whether it is visually distinct from the other styles
   - whether it is clipped, misplaced, covered, transparent to the point of illegibility, or overlaps system navigation/status bars
   - whether entrance and exit motion match its position (top, bottom, edge, bubble)
7. Test interactions on representative styles from every group, then on every style where practical:
   - tap to expand/collapse
   - next dhikr and completion/done
   - read / reading mode if present
   - counter increments and resets as designed
   - drag/move where supported
   - dismiss/stop and restart
8. Switch to at least one other app (use an available harmless system app or emulator app, such as Settings or Calculator) and verify that the floating overlay is truly above it. Capture screenshots. Return to Athkar and verify it remains controllable.
9. Test persistence: leave and return, rotate if the emulator supports it, and relaunch the app. Check whether enabled state and chosen style are retained.
10. Inspect notification behavior only if a notification is actually scheduled or triggered during the test. Do not infer remote push delivery from a local emulator run.

## Visual quality bar

The overlay should look like a deliberate, premium Android component, not a large settings card pasted over the screen. Look for:
- compact footprint and clear hierarchy
- legible Arabic typography and correct RTL alignment
- appropriate contrast and translucent surfaces that do not make text unreadable
- distinct, intentional layouts across styles (not 30 labels that all render the same capsule)
- polished spacing, corner radii and icon alignment
- no duplicated or ghosted text, overlapping controls, broken clipping or unexplained empty regions
- controls that are easy to tap without blocking the host app more than necessary

Do not reward a style merely because its name or thumbnail looks good. Judge the actual overlay on the emulator.

## Report requirements

In `results/<persona>/report.md`, start with device, Android version and locale. Include:
- overall verdict: pass / partial / fail
- a table or numbered list of all styles actually inspected (1–30), with visible / failed / not reached; never mark an untested style as passed
- screenshots for every important issue
- exact reproduction steps and expected vs actual behavior
- severity: blocker / major / minor / cosmetic
- separate findings for permission flow, overlay-above-other-apps, interactions, persistence and visual quality
- the five worst visual defects, ordered by impact
- a final score out of 10 based on the observed app, not the intended design

In `results/<persona>/findings.json`, preserve the standard schema and include concise issue titles and severities. If fewer than 30 styles were inspected, explicitly say so in the report.

## Important limitations

An Android emulator is not a physical Samsung phone. Do not claim to have validated Samsung battery management, real-device notification delivery, OEM permission behavior, or production performance. State clearly what the emulator could and could not verify.
