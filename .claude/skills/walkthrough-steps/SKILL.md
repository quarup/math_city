---
name: walkthrough-steps
description: Write or review the guided walk-through steps of a question generator (plan.md Phase 15), including the diagram highlight states they need. Use when adding `steps` to a generator in lib/domain/questions/, or when touching a walk-through's look on a diagram widget.
---

# Writing walk-through steps

A kid who misses a question no longer gets a red screen to tap past. The
game asks a few **much smaller questions about the same problem with the
same numbers**, then hands the whole problem back to solve alone. The rules
and the reasons are in plan.md, Phase 15; read its *Decisions* and *What
the build changed* before you start.

## Read these first

| What | Where |
|---|---|
| The step type and the consistency check | `lib/domain/questions/walkthrough.dart` |
| Steps on a picture (5 steps, marks on the plane) | `slopeFromTwoPoints` in `generators/function_generators.dart` |
| Steps with no picture, on a work board | `addFractionsUnlikeDenom` in `generators/fraction_generators.dart` |
| A word problem: story on the board, choose the operation, then do it | `addSub2stepWordProblems` in `word_problems/word_problem_generators.dart` |
| Steps typed onto the working itself | `fractionAOverB` (two boxes), `column_steps.dart` (column cells) |
| A widget's highlight states | `fraction_bar.dart`, `coordinate_plane.dart`, `column_arithmetic.dart` in `lib/presentation/diagrams/` |
| The colors | `lib/presentation/theme/walkthrough_colors.dart` |

## What a good walk-through is

1. **Two to five steps** (six is the hard limit). Each is one thing a kid
   can answer by looking at the screen: count, read off, one small sum, or
   a choice between ways to go on. If a step needs two operations, split
   it. If it needs none, drop it.
2. **The last step answers the question.** Its answer is the question's
   `correctAnswer` (or the pieces typed in place assemble into it).
   `walkthroughDefects` enforces this. The kid then meets the same
   question again alone, so the steps must be the route they can repeat.
3. **Same problem, same numbers.** Never a similar example. Every number
   in a prompt comes from the question or from an earlier step.
4. **Few words.** A prompt is one short question, at most 110 characters,
   at the reading level of the concept's grade. No "Great!", no
   explanations, no rule recited before the question. Use the words the
   generator's own explanation uses ("top" and "bottom" where it does).
   American English.
5. **What was worked out stays on the picture**, in green, for the rest
   of the walk-through. What the step asks about is orange. Nothing is
   kept in a list of sentences. A step's `diagram` is the *whole* picture
   for that step: the question's diagram plus this step's highlight plus
   everything earlier steps found.
6. **Don't show the same thing twice.** If the sum is on the board, the
   prompt says what it means in words ("9 fewer. How many cookies now?"),
   not the sum again.
7. **The answer must be findable on screen.** During a step the
   question's own prompt is *not* shown, only the step prompt and the
   step's diagram. Anything the kid needs (the numbers, the story) must be
   in one of those two. For a concept with no diagram use a
   `WorkBoardSpec`; for a word problem put the story in its `story` and
   light up the piece in question with `storyHighlights`.
8. **Wrong choices are the slips a kid would make** (added the bottoms,
   took the other number, off by one), not random numbers. Two or three
   distractors are both fine.
9. **A missed step shows the right answer as a ghost to copy.** So a step
   must make sense when its answer is simply handed over; don't build a
   step whose point is lost that way (for example "guess a number").

## Facts and names

Two families have nothing to work out in several operations, so their
walk-through is short: **one or two steps**, and never more than three.
A step here teaches a *way to get the answer next time*, on the same
problem with the same numbers. A missed question of these families also
comes back as the block's last question (`fact_concepts.dart`), so the
kid gets to use the way once more without help.

**Facts (the recall family): a strategy, with a picture where one fits.**
The first step asks for the half-way number of a strategy a teacher would
teach for this exact fact; the last step is the fact.

- Adding and taking away within 10: the two groups as counters
  (`AreaGridSpec` count layout) or a hop on a `NumberLineSpec`; one step
  ("Start at 6. Count on 3 more. Where do you land?") is enough.
- Crossing ten (8 + 5, 13 − 5): make ten. "How many more does 8 need to
  make 10?" then "10 and 3 more?".
- Two-digit mental sums: break apart tens and ones on a work board.
- Multiplication: a known fact plus a bit. ×2 is a double, ×4 a double
  of the double, ×5 half of ×10, ×6 is ×5 plus one more group, ×9 is ×10
  take away one group, 7 × 8 is 5 × 8 and 2 × 8. An array
  (`AreaGridSpec`) split in two colors shows the two parts.
- Division: the multiplication it undoes ("? × 6 = 42").
- Counting on and skip counting: the numbers so far on a number line or
  board, "How big is each jump?", then the next number.
- Squares, cubes, powers of ten: the product written out on the board.

Pick the strategy from the numbers of the question (8 + 2 needs no
make-ten; 9 + 6 does). When no strategy beats knowing it (2 + 1), use a
single counting step on the picture.

**Names (the names family): the defining feature first, then the name.**
Step one asks about the feature that decides the answer, observed on
this very instance, with that part of the picture orange: "How many
sides does it have?", "Do these two lines ever meet?", "Can 21 be shared
into equal groups: 3 × ? = 21". The last step asks for the name or the
verdict, its choices being the question's own. For a rule or property
("which shows the commutative property?") the feature is what changed and
what stayed: "Are the numbers the same on both sides? What moved?".

Do not invent a feature step where the feature *is* the answer (which
numeral is this?). There a single step that points at the thing, or no
walk-through at all, is right: list the concept as skipped with the
reason.

## Bundled questions

33 concepts also serve questions from `assets/data/dataset_questions/`.
Their steps come from `dataset_fact_steps.dart` (fixed wordings, parsed
into numbers for the generator's own step builders) and
`dataset_story_steps.dart` (worked lines of a story, and the four
dataset-only concepts). When you change a shared step builder, the
bundled half changes with it: `dataset_steps_test.dart` checks every item,
and `WALK_SHOTS_DATASET=1` pictures them.

## The API in short

```dart
WalkthroughStep(
  prompt: 'From A to B, how far across do you go?',
  answer: '4',
  distractors: stepDistractors([rise.abs(), run + 1], answer: run),
  entry: StepEntry.auto,      // see below
  answerFormat: AnswerFormat.integer,
  diagram: ...,               // the whole picture for this step
  practices: 'sub_within_20', // optional: an earlier concept this step is
)
```

- `entry`: `auto` follows the block (typed when the answer can be typed,
  else choices); `choices` for words and expressions; `keypad` for a
  number read or counted off the picture, where four choices would give
  it away; `inPlace` only for the two-box fraction and column cells.
- `stepDistractors(candidates, answer:)` (in `distractors.dart`) makes up
  to three integer distractors from the slips you name, without drawing
  from the `Random`. **Adding steps must not change the question a seed
  produces**: build steps after every field of the question is computed,
  and if you do need `rand` for a step, draw from it last.
- `practices` must be a real concept ID from the catalog (check
  `lib/domain/concepts/`), and only where the step *is* that concept.
  Leave it out when unsure.
- `WalkthroughStep`, `StepEntry`, `WorkBoardSpec`, `WorkLine` and
  `DiagramMark` come with the `generated_question.dart` import every
  generator already has.
- A generator with several question variants needs steps for each
  variant. Where one variant has no sensible steps, give that variant
  `steps: null` and say so in your report.
- Don't change the question itself (prompt, answer, distractors,
  explanation) unless it is wrong; if you do, say so in your report.

## Highlight states on a diagram widget

When steps need to point at part of a picture:

- Add **optional** fields to the widget's spec in `diagram_spec.dart`
  whose defaults leave today's rendering untouched. Prefer a
  `DiagramMark` (`none`, `asking`, `worked`) per part over booleans.
- Draw with the colors in `walkthrough_colors.dart` (`markStroke`,
  `markInk`, the `kStep…` constants): orange = asked about, green =
  worked out. No new colors.
- A worked value is written *on* the picture where it belongs (the
  length on the side, the count under the column), readable at phone
  size, never overlapping another label.
- The widget must still fit: the flow test plays every walk-through at
  five screen sizes and fails on any overflow.

## Checking your work

In a fresh worktree run `flutter pub get` once. Then, every time:

```sh
dart format lib test && dart analyze
flutter test test/domain/questions/walkthrough_consistency_test.dart
flutter test test/presentation/question/walkthrough_flow_test.dart
```

The consistency test runs `walkthroughDefects` on every concept for 300
seeds; the flow test taps through every walk-through on five screen sizes
in both input modes. Neither needs editing for a new concept.

**Then look at it.** This writes a picture of every step without a device:

```sh
WALK_SHOTS_OUT=/some/scratch/dir WALK_SHOTS_CONCEPTS=id_one,id_two \
  flutter test test/presentation/question/walkthrough_flow_test.dart \
  --plain-name 'walk-through pictures'
```

`WALK_SHOTS_SEED=n` picks another question, `WALK_SHOTS_KEYPAD=1` a typing
block. It writes `<id>__question.png`, `__stepN.png`, `__ghost.png` (step
1 missed) and `__redo.png`. Open the pictures (at least two seeds per
concept, one of them in keypad mode) and read each step as the kid would:
can the answer be found on this screen? Is what the step asks about
orange, and what was found green and still there? Is anything cut off,
overlapping, tiny, or said twice? Fix and look again.

Before you finish, run the whole suite (`flutter test`); existing tests
must pass without being loosened.

## After the steps are in

The person coordinating runs `/ux-sweep` over the touched sections on a
simulator (it plays walk-throughs as a fourth pass) and updates plan.md and
`tools/curriculum/walkthrough_families.tsv`.
