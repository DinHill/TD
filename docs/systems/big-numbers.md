---
title: Big numbers (past 1e308)
type: system
tags: [incremental, big-numbers, formatting, leaderboards, saving]
summary: Storing, formatting, comparing and ranking numbers beyond double precision in incremental games.
---

# Big numbers

## When you need it

Normal Luau numbers are doubles: exact integers to 2^53 (~9e15), max ~1.8e308. Up to ~1e15 plain
numbers are fine (use `shared/Utils/Number.luau` to abbreviate). Beyond that - incremental games
with exponential reset layers - use a big-number library.

## Rules

- In memory: `{ Sign, Layer, Exp }`-style object. Saved as a compact string (`"Layer;Exp"`).
- Convert **once at the boundary**: load → convert, do math in the library, save → string. Never
  mix plain numbers and big numbers in one field; one canonical type per saved key.
- Config values written as strings like `"1e13"` and converted once when the config loads.
- Compare thresholds with library comparisons (`meeq(v, x)`), never `==` on floats.
- Format with the same suffixes as `shared/Utils/Number.luau`: "", K, M, B, T, Qa, Qi, Sx, Sp,
  Oc, No, Dc. Past the last one, use letter suffixes (AA...ZZ), then layer notation; offer a
  "scientific notation" setting.
- Analytics and anything that needs a plain number: a `toSafeNumber` that clamps (inf above 1e308).

## Leaderboards

OrderedDataStore only stores integers. Encode the big number into a **monotonic integer ≤ 2^53**
(e.g. layer and exponent packed so order is preserved). Decode for display.

## Build notes

- Up to ~1e15: plain numbers in `DataTemplate`, shown with `shared/Utils/Number.luau`.
- Past that: the big-number fields in `DataTemplate` are strings; convert in the service that owns
  them, never in UI or remotes. Changing a field from number to string needs a `DataVersion` bump
  and a step in `src/server/Migrations.luau`.

## Pitfalls

- Values that were sometimes numbers and sometimes strings in the same key caused bugs.
- Library results must be normalized (`correct`) after each operation or they drift.

## Related

- [Simulator and incremental](../genres/simulator.md), [Leaderboards](leaderboards.md)
