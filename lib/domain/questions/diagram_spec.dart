/// Sealed family of diagram specifications. The domain layer constructs
/// these as plain Dart values; the presentation layer dispatches on the
/// concrete type to render the corresponding widget.
///
/// Add a new subclass per supported widget kind (see curriculum.md §6).
sealed class DiagramSpec {
  const DiagramSpec();
}

/// A horizontal bar partitioned into [denominator] equal segments, with
/// the first [numerator] segments shaded.
class FractionBarSpec extends DiagramSpec {
  const FractionBarSpec({
    required this.numerator,
    required this.denominator,
    this.subdivideShaded,
    this.subdivideAll,
    this.bars = 1,
    this.readShading = false,
    this.count,
    this.found,
    this.sliver = DiagramMark.none,
    this.working,
    this.label,
    this.against,
  }) : assert(denominator > 0, 'denominator must be > 0'),
       assert(numerator >= 0, 'numerator must be >= 0'),
       assert(
         subdivideShaded == null || subdivideShaded >= 2,
         'subdivideShaded must be >= 2 when set',
       ),
       assert(
         subdivideAll == null || subdivideAll >= 2,
         'subdivideAll must be >= 2 when set',
       ),
       assert(bars >= 1, 'bars must be >= 1');

  final int numerator;
  final int denominator;

  /// When set, each shaded segment is split into this many equal
  /// sub-pieces with the first one highlighted — shows "1/n ÷ m": the
  /// bar then reads as n × m pieces and the highlighted sliver is the
  /// answer 1/(n·m).
  final int? subdivideShaded;

  /// When set, EVERY segment (shaded and unshaded) is split into this
  /// many equal sub-pieces by lighter interior lines — the equivalence
  /// picture: heavy lines show n/d, light lines show the same bar as
  /// (n·m)/(d·m).
  final int? subdivideAll;

  /// Number of identical bars stacked vertically. More than 1 shows
  /// "m ÷ 1/n": m wholes each cut into n pieces, so the kid counts
  /// m × n pieces.
  final int bars;

  /// The question asks the kid to read what's shaded ("What fraction is
  /// shaded?"), so the bar draws high-contrast — near-black on light gray —
  /// instead of the theme colors.
  final bool readShading;

  /// Walk-through highlight: which parts the kid is counting. The counted
  /// parts are outlined and numbered 1, 2, 3… underneath; with
  /// [FractionBarCount.shaded] the rest are dimmed. Null: no highlight.
  ///
  /// On a bar whose parts are cut into smaller pieces ([subdivideAll],
  /// [subdivideShaded]) the number under a counted part is how many pieces
  /// it holds (`3 3 3 3`), not its position, so the kid sees the groups.
  final FractionBarCount? count;

  /// Walk-through highlight: something an earlier step worked out about a
  /// whole bar, written on it in green (`12 pieces`). One bar carries it on
  /// a bracket across its top; stacked bars each carry it at their right
  /// end. Null: nothing.
  final String? found;

  /// Walk-through state of the highlighted sliver of [subdivideShaded]
  /// (the one small piece the answer names).
  final DiagramMark sliver;

  /// Walk-through highlight: the sum this step asks for (`1 × 3 = ?`),
  /// written in orange under the bar in place of the counting numbers. For
  /// where the number under a part would be the answer itself.
  final String? working;

  /// What this bar shows (`1/7`), written at its left end. Null: nothing.
  final String? label;

  /// A second bar of the same length drawn underneath, to compare the two:
  /// the same whole cut into other parts. Give both a [label]. The pair
  /// carries no counting numbers.
  final FractionBarSpec? against;
}

/// Which parts of a [FractionBarSpec] a walk-through step is counting.
enum FractionBarCount {
  /// Every part ("how many equal parts?").
  all,

  /// Only the shaded parts ("how many are shaded?").
  shaded,
}

/// A single arc-shaped hop on a number line, optionally labelled.
class NumberLineHop {
  const NumberLineHop({
    required this.from,
    required this.to,
    this.label,
    this.mark = DiagramMark.none,
  });

  final num from;
  final num to;
  final String? label;

  /// Walk-through state: the hop a step asks about, or one already made.
  final DiagramMark mark;
}

/// A bracket drawn above a stretch of a number line during a walk-through,
/// with a short [label] over it ("? parts", "10 parts"). Brackets stack
/// upward in list order, the first one nearest the line.
class NumberLineSpan {
  const NumberLineSpan({
    required this.from,
    required this.to,
    required this.mark,
    this.label,
  });

  final num from;
  final num to;
  final DiagramMark mark;
  final String? label;
}

/// One tick of a number line picked out during a walk-through: the tick is
/// drawn in the [mark] color and [label] is written under it (`?` for the
/// value a step asks for, the value once it is worked out). With
/// [DiagramMark.none] the label is a plain given. A label that would
/// overprint wins over the axis's own labels.
class NumberLineTick {
  const NumberLineTick({
    required this.value,
    this.mark = DiagramMark.none,
    this.label,
  });

  final num value;
  final DiagramMark mark;
  final String? label;
}

/// A horizontal number line from [min] to [max], with [divisions] equal
/// tick marks. [markedPoints] are highlighted dots; [hops] are arcs.
class NumberLineSpec extends DiagramSpec {
  const NumberLineSpec({
    required this.min,
    required this.max,
    required this.divisions,
    this.markedPoints = const [],
    this.hops = const [],
    this.labelledValues,
    this.spans = const [],
    this.ticks = const [],
  }) : assert(divisions > 0, 'divisions must be > 0');

  final num min;
  final num max;
  final int divisions;
  final List<num> markedPoints;
  final List<NumberLineHop> hops;

  /// The only tick values that get a label, when set — so the child has
  /// to count ticks from them. Null labels whole-number ticks, thinned to
  /// fit.
  final List<num>? labelledValues;

  /// Walk-through brackets above the line. Empty outside a walk-through.
  final List<NumberLineSpan> spans;

  /// Walk-through ticks with a colored label. Empty outside a walk-through.
  final List<NumberLineTick> ticks;
}

/// A `rows × cols` grid where the top `shadedRows` rows and the left
/// `shadedCols` columns are both shaded. The intersection cells (top-left
/// `shadedRows × shadedCols` rectangle) are highlighted in a stronger
/// color to depict the product of two fractions: a/cols × b/rows visually
/// reads as the deepest-shaded rectangle out of the whole grid.
class AreaGridSpec extends DiagramSpec {
  const AreaGridSpec({
    required this.rows,
    required this.cols,
    required this.shadedRows,
    required this.shadedCols,
    this.separateRows = false,
    this.rowsMark = DiagramMark.none,
    this.colsMark = DiagramMark.none,
    this.regions = const [],
    this.caption,
    this.captionMark = DiagramMark.none,
  }) : shadedCount = null,
       countedObjects = 0,
       askingObjects = 0,
       assert(rows > 0 && cols > 0, 'rows and cols must be > 0'),
       assert(
         shadedRows >= 0 && shadedRows <= rows,
         'shadedRows must be in 0..rows',
       ),
       assert(
         shadedCols >= 0 && shadedCols <= cols,
         'shadedCols must be in 0..cols',
       );

  /// Counting layout: exactly [count] objects laid out [cols] per row,
  /// filling row-major, with a shorter final row when `count` isn't a
  /// multiple of `cols`. Nothing is drawn beyond the last object, so the
  /// number of shapes on screen always equals `count`.
  ///
  /// The rows × columns constructor above can only shade whole rows and
  /// whole columns, so it cannot render an arbitrary count — asking it for
  /// 13 objects in a 2×7 grid draws 14. Use this for "how many objects are
  /// shown?" questions.
  const AreaGridSpec.count({
    required this.cols,
    required int count,
    this.countedObjects = 0,
    this.askingObjects = 0,
    this.separateRows = false,
  }) : shadedCount = count,
       rows = (count + cols - 1) ~/ cols,
       shadedRows = 0,
       shadedCols = 0,
       rowsMark = DiagramMark.none,
       colsMark = DiagramMark.none,
       regions = const [],
       caption = null,
       captionMark = DiagramMark.none,
       assert(cols > 0, 'cols must be > 0'),
       assert(count > 0, 'count must be > 0'),
       assert(
         countedObjects >= 0 &&
             askingObjects >= 0 &&
             countedObjects + askingObjects <= count,
         'counted + asking objects must fit in count',
       );

  final int rows;
  final int cols;
  final int shadedRows;
  final int shadedCols;

  /// Draw a visible gap between rows so each row reads as its own
  /// group. Used by the equal-groups / sharing concepts, where a fused
  /// rows×cols block read equally as "rows groups of cols" or "cols
  /// groups of rows" and ambiguously hinted at a wrong choice. In the
  /// counting layout each full row is also ringed (the pairs of `even_odd`),
  /// and a short last row is not.
  final bool separateRows;

  /// Non-null only for [AreaGridSpec.count] — the exact number of objects
  /// to draw, row-major. When set, `shadedRows`/`shadedCols` are unused.
  final int? shadedCount;

  // Walk-through highlight states (plan.md Phase 15). All default to
  // "nothing marked", which draws the grid exactly as before.

  /// A bracket down the left side spanning every row: `?` while a step
  /// asks how many rows (or groups) there are, the row count once found.
  final DiagramMark rowsMark;

  /// A bracket across the top spanning every column: `?` while a step asks
  /// how many are in one row (or group), the column count once found.
  final DiagramMark colsMark;

  /// Blocks of cells outlined for a step, each with an optional label at
  /// its center (the overlap of a fraction product, the two parts of a
  /// split array).
  final List<AreaGridRegion> regions;

  /// One short line under the grid in [captionMark]'s color, for a found
  /// value that belongs to the whole grid (`10 squares in all`).
  final String? caption;
  final DiagramMark captionMark;

  /// Counting layout only: the first this-many objects have been counted.
  /// They turn green and carry their counting numbers 1, 2, 3…
  final int countedObjects;

  /// Counting layout only: the next this-many objects (after
  /// [countedObjects]) are the ones the step asks about, ringed orange.
  final int askingObjects;
}

/// A block of cells of an [AreaGridSpec] outlined during a walk-through
/// step: [rows] × [cols] cells whose top-left cell is ([row], [col]).
class AreaGridRegion {
  const AreaGridRegion({
    required this.rows,
    required this.cols,
    required this.mark,
    this.row = 0,
    this.col = 0,
    this.label,
  }) : assert(rows > 0 && cols > 0, 'a region needs at least one cell'),
       assert(row >= 0 && col >= 0, 'row and col must be >= 0');

  final int row;
  final int col;
  final int rows;
  final int cols;

  /// Orange while asked about, green once worked out.
  final DiagramMark mark;

  /// Written at the region's center: `?` while asking, the value found.
  final String? label;
}

/// A 10×10 grid with the first [shadedCount] cells shaded in row-major
/// order (left-to-right, top-to-bottom). Visualises "N out of 100",
/// the canonical way to introduce a percent.
class PercentGridSpec extends DiagramSpec {
  const PercentGridSpec({
    required this.shadedCount,
    this.totalMark = DiagramMark.none,
    this.fullRowsMark = DiagramMark.none,
    this.lastRowMark = DiagramMark.none,
  }) : assert(
         shadedCount >= 0 && shadedCount <= 100,
         'shadedCount must be 0..100',
       );

  final int shadedCount;

  /// Walk-through state of the whole grid: outlined, with "? squares" or
  /// "100 squares" written under it.
  final DiagramMark totalMark;

  /// Walk-through state of the fully shaded rows: outlined, with `?` or
  /// their number of squares written beside them.
  final DiagramMark fullRowsMark;

  /// Walk-through state of the shaded squares in the part-shaded row:
  /// outlined, with `?` or their count written beside the row.
  final DiagramMark lastRowMark;
}

/// A round analog clock face showing [hour] (1–12) and [minute] (0–59).
class ClockSpec extends DiagramSpec {
  const ClockSpec({
    required this.hour,
    required this.minute,
    this.hourHandMark = DiagramMark.none,
    this.minuteHandMark = DiagramMark.none,
    this.arcs = const [],
    this.notes = const [],
  }) : assert(hour >= 1 && hour <= 12, 'hour must be 1–12'),
       assert(minute >= 0 && minute < 60, 'minute must be 0–59');

  final int hour;
  final int minute;

  /// Walk-through state of the hour hand. [DiagramMark.asking] draws it
  /// orange; [DiagramMark.worked] draws it green and rings the numeral
  /// [hour] (the hour the kid read off).
  final DiagramMark hourHandMark;

  /// Walk-through state of the minute hand (orange or green).
  final DiagramMark minuteHandMark;

  /// Walk-through only: stretches of the rim the minute hand sweeps,
  /// drawn over it (the minutes being counted, the jump being added).
  final List<ClockArc> arcs;

  /// Walk-through only: what has been read off so far, written in a row
  /// under the face (`hour 7`, `minutes ?`).
  final List<ClockNote> notes;
}

/// A stretch of a clock's rim from [fromMinute] clockwise to [toMinute],
/// in minutes past 12. [toMinute] may pass 60 (45 → 70 crosses the 12).
/// Only drawn in walk-throughs.
class ClockArc {
  const ClockArc({
    required this.fromMinute,
    required this.toMinute,
    this.mark = DiagramMark.asking,
  }) : assert(toMinute >= fromMinute, 'an arc runs clockwise');

  final int fromMinute;
  final int toMinute;
  final DiagramMark mark;
}

/// A short label under a clock face during a walk-through, in its
/// [mark]'s color: the value an earlier step found, or the one being
/// asked for (write its unknown as `?`).
class ClockNote {
  const ClockNote(this.text, {this.mark = DiagramMark.worked});

  final String text;
  final DiagramMark mark;
}

/// A single labelled point on a coordinate plane.
class CoordinatePlanePoint {
  const CoordinatePlanePoint({
    required this.x,
    required this.y,
    this.label,
    this.mark = DiagramMark.none,
    this.guides = true,
  });

  final int x;
  final int y;

  /// Short label (typically a single letter A/B/C/D) drawn next to the
  /// point. `null` means draw the dot with no label.
  final String? label;

  /// Walk-through state. [DiagramMark.asking] rings the point and drops
  /// dashed guides to both axes; [DiagramMark.worked] draws its label in
  /// green (put the coordinates the kid found in the label: `A (2, 3)`).
  final DiagramMark mark;

  /// Whether an asking point drops its dashed guides to the axes. Turn
  /// off when the step only points at the dot (a crossing, an image
  /// point) and a [CoordinatePlaneSegment] shows the way to it.
  final bool guides;
}

/// Walk-through state of one part of a diagram. Shared by every widget's
/// highlight fields so the colors mean the same thing everywhere: orange
/// is "this is what the step is asking about", green is "you worked this
/// out".
enum DiagramMark {
  /// Drawn as usual.
  none,

  /// The part the current step asks about: orange, with a `?` where a
  /// value goes.
  asking,

  /// Something an earlier step worked out: green, with its value.
  worked,
}

/// A labelled stretch between two grid points on a coordinate plane: the
/// rise and the run of a slope, a side length, the steps across and up to
/// a point, a whole grid line to look along. Usually horizontal or
/// vertical; a slanted one (the distance between two points) works too.
/// Only drawn in walk-throughs. A stretch of no length draws nothing.
class CoordinatePlaneSegment {
  const CoordinatePlaneSegment({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.mark,
    this.label,
    this.labelFlipped = false,
  });

  final int x1;
  final int y1;
  final int x2;
  final int y2;

  /// [DiagramMark.asking] (orange) or [DiagramMark.worked] (green).
  /// [DiagramMark.none] draws a thinner dark stroke: a stretch that is
  /// part of the picture but neither asked about nor found yet.
  final DiagramMark mark;

  /// The value beside the segment: `?` while asked, the number once
  /// worked. Null draws the segment alone.
  final String? label;

  /// Where the label sits. By default right of a vertical stretch, under
  /// a horizontal one and above a slanted one; flipped puts it on the
  /// other side (for the side of a shape whose inside is that way). The
  /// widget still moves a label that would leave the plot.
  final bool labelFlipped;
}

/// One five-number summary (min / Q1 / median / Q3 / max) for one box
/// plot. Multiple summaries are stacked vertically inside a single
/// [BoxPlotSpec] to support compare-two-distributions tasks.
class BoxPlotSummary {
  const BoxPlotSummary({
    required this.label,
    required this.min,
    required this.q1,
    required this.median,
    required this.q3,
    required this.max,
    this.marks = const {},
    this.note,
    this.noteMark = DiagramMark.none,
  }) : assert(
         min <= q1 && q1 <= median && median <= q3 && q3 <= max,
         'five-number summary must be in non-decreasing order',
       );

  /// Short row label shown to the left of the box (e.g. "A", "B", or
  /// "Class A"). For single-distribution plots, callers usually pass
  /// the empty string.
  final String label;
  final int min;
  final int q1;
  final int median;
  final int q3;
  final int max;

  /// Walk-through highlights, per part. [DiagramMark.asking] draws the
  /// part orange with a `?` above it and a dashed line down to the axis;
  /// [DiagramMark.worked] draws it green with its value above it. Parts
  /// left out are drawn as usual.
  final Map<BoxPlotPart, DiagramMark> marks;

  /// A short line under this row's box for something worked out from
  /// several parts ("IQR = 26", "range = ?"), colored by [noteMark].
  final String? note;
  final DiagramMark noteMark;

  /// The value at [part].
  int valueAt(BoxPlotPart part) => switch (part) {
    BoxPlotPart.min => min,
    BoxPlotPart.q1 => q1,
    BoxPlotPart.median => median,
    BoxPlotPart.q3 => q3,
    BoxPlotPart.max => max,
  };

  /// This summary with other walk-through highlights.
  BoxPlotSummary marked({
    Map<BoxPlotPart, DiagramMark> marks = const {},
    String? note,
    DiagramMark noteMark = DiagramMark.none,
  }) => BoxPlotSummary(
    label: label,
    min: min,
    q1: q1,
    median: median,
    q3: q3,
    max: max,
    marks: marks,
    note: note,
    noteMark: noteMark,
  );
}

/// A two-way frequency table with a header row + header column + body
/// cells. `counts[r][c]` is the count for row `r` and column `c`. Row
/// and column totals are computed on the fly when [showTotals] is true.
///
/// Used by `two_way_table_construct`, `two_way_relative_frequency`.
class TwoWayTableSpec extends DiagramSpec {
  const TwoWayTableSpec({
    required this.title,
    required this.rowLabels,
    required this.colLabels,
    required this.counts,
    this.showTotals = true,
    this.rowMarks = const {},
    this.colMarks = const {},
    this.cellMarks = const [],
  }) : assert(rowLabels.length >= 2, 'need ≥ 2 rows'),
       assert(colLabels.length >= 2, 'need ≥ 2 cols');

  final String title;
  final List<String> rowLabels;
  final List<String> colLabels;
  final List<List<int>> counts;
  final bool showTotals;

  /// Walk-through only: whole rows to tint, heading and totals included,
  /// by row index. `rowLabels.length` is the Total row and -1 the row of
  /// column headings.
  final Map<int, DiagramMark> rowMarks;

  /// Walk-through only: whole columns to tint, by column index.
  /// `colLabels.length` is the Total column and -1 the column of row
  /// headings.
  final Map<int, DiagramMark> colMarks;

  /// Walk-through only: single cells to ring (asking) or keep green
  /// (worked). A cell's mark wins over its row's and column's.
  final List<TwoWayCellMark> cellMarks;
}

/// One marked cell of a [TwoWayTableSpec]. [row] and [col] index the body
/// counts; `rowLabels.length` / `colLabels.length` address the totals.
class TwoWayCellMark {
  const TwoWayCellMark(this.row, this.col, this.mark);

  final int row;
  final int col;
  final DiagramMark mark;
}

/// One stage of a compound experiment in a [TreeDiagramSpec]: a stage
/// name (e.g. "Coin" or "Spinner") plus the possible outcome labels at
/// that stage (e.g. `["H", "T"]`).
class TreeDiagramStage {
  const TreeDiagramStage({
    required this.label,
    required this.outcomes,
  }) : assert(outcomes.length >= 2, 'each stage needs ≥ 2 outcomes');

  final String label;
  final List<String> outcomes;
}

/// A probability tree diagram for a compound experiment of
/// `stages.length` stages. Branching factor at stage i is
/// `stages[i].outcomes.length`; total leaves = product of branching
/// factors.
///
/// Used by `tree_diagram` and `compound_event_probability`.
class TreeDiagramSpec extends DiagramSpec {
  const TreeDiagramSpec({
    required this.stages,
    this.stageMarks = const [],
    this.leavesMark = DiagramMark.none,
    this.path = const [],
    this.pathMark = DiagramMark.none,
  }) : assert(stages.length >= 2, 'need ≥ 2 stages for a tree');

  final List<TreeDiagramStage> stages;

  /// Walk-through only, one entry per stage (missing entries are
  /// [DiagramMark.none]). Asking: the branches out of that stage's first
  /// dot are orange, with a `?` beside the row. Worked: the number of
  /// branches per dot is written beside the row in green.
  final List<DiagramMark> stageMarks;

  /// Walk-through only: the count of the bottom row. Asking colors the
  /// leaf labels orange over a "? outcomes" caption; worked writes
  /// "N outcomes" under them in green.
  final DiagramMark leavesMark;

  /// Walk-through only: one outcome index per stage, naming a route from
  /// the top dot down to one leaf, drawn in [pathMark]'s color.
  final List<int> path;
  final DiagramMark pathMark;

  /// Total number of leaves (= number of distinct outcome sequences).
  int get leafCount {
    var n = 1;
    for (final s in stages) {
      n *= s.outcomes.length;
    }
    return n;
  }
}

/// A box plot (a.k.a. box-and-whisker plot) along a horizontal axis
/// spanning [minX] to [maxX] (display units). One row per [BoxPlotSummary].
///
/// Used by `box_plot`, `compare_two_distributions`.
class BoxPlotSpec extends DiagramSpec {
  const BoxPlotSpec({
    required this.title,
    required this.axisLabel,
    required this.summaries,
    required this.minX,
    required this.maxX,
    this.tickStep = 5,
  }) : assert(summaries.length >= 1, 'need at least one summary'),
       assert(maxX > minX, 'maxX must be > minX'),
       assert(tickStep > 0, 'tickStep must be > 0');

  final String title;
  final String axisLabel;

  /// One or more five-number summaries, drawn top-to-bottom.
  final List<BoxPlotSummary> summaries;

  final int minX;
  final int maxX;

  /// Major-tick spacing on the x-axis. Tick labels are drawn at every
  /// multiple of [tickStep] inside `[minX, maxX]`.
  final int tickStep;
}

/// The five places a box plot is read at, for walk-through highlights
/// ([BoxPlotSummary.marks]).
enum BoxPlotPart { min, q1, median, q3, max }

/// A histogram with `counts.length` adjacent bins, each of width [binWidth]
/// starting at [binStart]. The y-axis is scaled by [scale] (1 for unscaled
/// — every gridline is one unit). Bin i covers `[binStart + i·binWidth,
/// binStart + (i+1)·binWidth)`.
///
/// Used by `histogram`, `describe_distribution`.
class HistogramSpec extends DiagramSpec {
  const HistogramSpec({
    required this.title,
    required this.axisLabel,
    required this.counts,
    required this.binStart,
    required this.binWidth,
    required this.scale,
    required this.maxY,
    this.binMarks = const [],
    this.binNotes = const [],
    this.guideBins = const [],
    this.markedEdges = const [],
    this.edgeMark = DiagramMark.none,
    this.markedLevels = const [],
    this.levelMark = DiagramMark.none,
  }) : assert(counts.length >= 2, 'need at least 2 bins'),
       assert(binWidth > 0, 'binWidth must be > 0'),
       assert(scale > 0, 'scale must be > 0'),
       assert(maxY > 0, 'maxY must be > 0'),
       assert(maxY % scale == 0, 'maxY must be a multiple of scale');

  /// Header above the plot, e.g. "Math test scores".
  final String title;

  /// Caption under the x-axis identifying the unit, e.g. "Score".
  final String axisLabel;

  /// Bin counts left-to-right. `counts[i]` is the frequency in
  /// `[binStart + i·binWidth, binStart + (i+1)·binWidth)`.
  final List<int> counts;

  final int binStart;
  final int binWidth;

  /// y-axis gridline spacing. Same role as [BarChartSpec.scale].
  final int scale;

  /// Top of the y-axis, a multiple of [scale].
  final int maxY;

  /// Walk-through state per bin (aligned with [counts]; empty = all
  /// [DiagramMark.none]). Same meaning as [BarChartSpec.barMarks].
  final List<DiagramMark> binMarks;

  /// Walk-through text above each bin's bar (aligned with [counts]; an
  /// empty string or a missing entry draws nothing). Same meaning as
  /// [BarChartSpec.barNotes].
  final List<String> binNotes;

  /// Indices of bins with a dashed level line from the top of the bar
  /// across to the y-axis, in the bin's mark color.
  final List<int> guideBins;

  /// Bin-boundary values on the x-axis (`80`, `90`) whose labels are drawn
  /// in [edgeMark]'s color. Empty for none.
  final List<int> markedEdges;
  final DiagramMark edgeMark;

  /// y-axis values whose tick labels are drawn in [levelMark]'s color (the
  /// two numbers a bar's top sits between). Empty for none.
  final List<int> markedLevels;
  final DiagramMark levelMark;
}

/// A dot plot (a.k.a. line plot) — a horizontal axis from [minX] to [maxX]
/// with one tick per integer, and a vertical stack of dots above each tick
/// representing the count of that value in [values].
///
/// Used by `line_plot_whole`, `dot_plot`. Fractional-position support is
/// a separate spec / widget extension when needed (see curriculum.md
/// `line_plot_fractional`).
class DotPlotSpec extends DiagramSpec {
  const DotPlotSpec({
    required this.title,
    required this.axisLabel,
    required this.values,
    required this.minX,
    required this.maxX,
    this.observationNoun,
    this.denominator = 1,
    this.columnMarks = const [],
    this.notes = const [],
    this.firstUnit = DiagramMark.none,
  }) : assert(maxX > minX, 'maxX must be > minX'),
       assert(values.length > 0, 'need at least one value'),
       assert(denominator > 0, 'denominator must be > 0'),
       assert(
         minX % denominator == 0 && maxX % denominator == 0,
         'minX and maxX must be whole-number multiples of denominator',
       );

  /// Header above the plot, e.g. "Plant heights" or "Books read".
  final String title;

  /// Short caption under the axis identifying the unit, e.g. "Centimetres".
  final String axisLabel;

  /// Singular name for what one dot stands for, e.g. "family" or
  /// "pencil". The widget renders it as a key ("● = 1 family") under the
  /// axis label. Without it nothing on screen says what a dot counts,
  /// which readers have to infer — every themed plot should set it.
  final String? observationNoun;

  /// The data points. Duplicates are stacked vertically above the
  /// corresponding axis tick. Every value satisfies `minX <= v <= maxX`
  /// and represents `v / denominator` display units.
  final List<int> values;

  /// Internal axis range in units of `1/denominator`. Both endpoints
  /// must be whole-number multiples of [denominator] so the major ticks
  /// land on integer display values.
  final int minX;
  final int maxX;

  /// `1` for an integer dot plot (default). `2` / `4` / `8` for a line
  /// plot at half / quarter / eighth precision: internal units divide by
  /// this to give the display value. Used by `line_plot_fractional`,
  /// `line_plot_fraction_word`, `line_plot_5th_grade_ops`.
  final int denominator;

  /// Walk-through highlights on single columns (the stack above one
  /// tick). Empty draws the plot as usual.
  final List<DotPlotColumnMark> columnMarks;

  /// Walk-through lines under the plot for what was worked out from
  /// several columns ("5 values", "8 + 8 + 1 + 3 = 20"), each colored by
  /// its mark. Short ones share a line.
  final List<DotPlotNote> notes;

  /// Walk-through state of the stretch from [minX] to the next whole
  /// number: a hop over each of its equal parts, to be counted.
  final DiagramMark firstUnit;

  /// This plot with other walk-through highlights.
  DotPlotSpec marked({
    List<DotPlotColumnMark> columns = const [],
    List<DotPlotNote> notes = const [],
    DiagramMark firstUnit = DiagramMark.none,
  }) => DotPlotSpec(
    title: title,
    axisLabel: axisLabel,
    observationNoun: observationNoun,
    values: values,
    minX: minX,
    maxX: maxX,
    denominator: denominator,
    columnMarks: columns,
    notes: notes,
    firstUnit: firstUnit,
  );
}

/// A walk-through highlight on one column of a [DotPlotSpec]: the dots
/// stacked above [value] and the tick under them.
class DotPlotColumnMark {
  const DotPlotColumnMark(
    this.value, {
    this.dots = DiagramMark.none,
    this.tick = DiagramMark.none,
    this.label,
  });

  /// Which column, in the plot's internal units (like
  /// [DotPlotSpec.values]). The column may be empty (a mean that is not
  /// a data value).
  final int value;

  /// Color of the column's dots and of [label]: orange while asked
  /// about, green once worked out.
  final DiagramMark dots;

  /// The tick under the column: [DiagramMark.asking] writes an orange `?`
  /// where its number goes, [DiagramMark.worked] writes the number in
  /// green (as a mixed number on a fractional plot, where minor ticks
  /// are otherwise unlabelled).
  final DiagramMark tick;

  /// Written above the stack: the count (`3`, or `?` while asked), or
  /// the value itself on a plot whose axis is too squeezed to read.
  final String? label;
}

/// One worked-out line under a [DotPlotSpec].
class DotPlotNote {
  const DotPlotNote(this.text, {this.mark = DiagramMark.worked});

  final String text;
  final DiagramMark mark;
}

/// A vertical bar chart with one bar per category. `labels` and `values`
/// are parallel lists. The y-axis runs from 0 to [maxY] with a gridline
/// every [scale] units (so `maxY / scale` horizontal gridlines).
///
/// Used by `bar_graph_read`, `bar_graph_compare`, and
/// `scaled_bar_graph_read`. For unscaled charts pass `scale: 1`; every
/// value must be a non-negative multiple of [scale] (the widget assumes
/// bars land exactly on gridlines).
class BarChartSpec extends DiagramSpec {
  const BarChartSpec({
    required this.title,
    required this.labels,
    required this.values,
    required this.scale,
    required this.maxY,
    this.barMarks = const [],
    this.barNotes = const [],
    this.guideBars = const [],
    this.axisMark = DiagramMark.none,
    this.axisNote = '',
    this.footer = '',
    this.footerMark = DiagramMark.none,
  }) : assert(labels.length == values.length, 'labels & values must align'),
       assert(labels.length >= 2, 'need at least 2 bars'),
       assert(scale > 0, 'scale must be > 0'),
       assert(maxY > 0, 'maxY must be > 0'),
       assert(maxY % scale == 0, 'maxY must be a multiple of scale');

  /// Header above the chart, e.g. "Favorite fruit" or "Materials at the site".
  final String title;

  /// Category labels shown under each bar.
  final List<String> labels;

  /// Bar heights (same length as [labels]). Must be non-negative multiples
  /// of [scale]; must not exceed [maxY].
  final List<int> values;

  /// y-axis gridline spacing. `1` for an unscaled chart; otherwise the
  /// scale factor (2, 5, 10, …) that turns gridline counts into values.
  final int scale;

  /// Top of the y-axis; a multiple of [scale]. Should be just above
  /// `values.reduce(max)` so the chart isn't dominated by empty space.
  final int maxY;

  /// Walk-through state per bar (aligned with [labels]; empty = all
  /// [DiagramMark.none]). An asking bar is orange, a worked bar green.
  final List<DiagramMark> barMarks;

  /// Walk-through text above each bar (aligned with [labels]; an empty
  /// string or a missing entry draws nothing): `?` on the bar being read,
  /// the value the kid read on a worked bar. Drawn in the bar's mark color.
  final List<String> barNotes;

  /// Indices of bars with a dashed level line from the top of the bar
  /// across to the y-axis, in the bar's mark color: "follow the top
  /// across to the numbers".
  final List<int> guideBars;

  /// Walk-through state of the y-axis numbers: orange while a step asks
  /// what they count by, green once the kid has said.
  final DiagramMark axisMark;

  /// Short text above the y-axis in [axisMark]'s color, e.g. `by 5s`.
  final String axisNote;

  /// One line of working under the chart (`9 − 5 = ?`), in [footerMark]'s
  /// color. Empty draws nothing.
  final String footer;
  final DiagramMark footerMark;
}

/// A semicircular protractor with one ray fixed along the 0°-180° base
/// line and a second ray at [angleDeg] (measured CCW from the 0° mark
/// on the right). The renderer draws the half-circle, tick labels at
/// every 10°, the two rays, and an arc inside the angle.
///
/// Used by `measure_angle_protractor`, `draw_angle_protractor`.
class ProtractorSpec extends DiagramSpec {
  const ProtractorSpec({
    required this.angleDeg,
    this.showAngleLabel = false,
    this.baseRayMark = DiagramMark.none,
    this.rayMark = DiagramMark.none,
    this.scaleMarks = const {},
    this.countFromDeg,
  }) : assert(angleDeg >= 0 && angleDeg <= 180, 'angleDeg in 0..180');

  /// Angle between the two rays, in degrees (0..180).
  final int angleDeg;

  /// If true, render `${angleDeg}°` inside the wedge — used as a hint
  /// for the "draw angle" task (the kid is shown the target angle).
  final bool showAngleLabel;

  /// Walk-through state of the flat ray along 0°.
  final DiagramMark baseRayMark;

  /// Walk-through state of the ray at [angleDeg].
  final DiagramMark rayMark;

  /// Walk-through state of numbers printed on the scale, by their value
  /// (`{0: DiagramMark.worked}`): the number is drawn bold on a chip.
  /// Only the printed numbers (every 20°) can be marked.
  final Map<int, DiagramMark> scaleMarks;

  /// When set, the ticks after this scale number up to the ray are drawn
  /// as "asking": the ones the step has the kid count along.
  final int? countFromDeg;
}

/// A horizontal ruler showing a marked object measuring some fraction
/// of the ruler's length. Lengths are tracked in units of
/// `1/subdivisions` so a 3.5 cm object on a half-centimetre ruler is
/// `markedLength = 7` with `subdivisions = 2`. The renderer draws major
/// ticks at every whole unit (labelled) and minor ticks at every
/// subdivision (unlabelled).
///
/// Used by `measure_with_ruler_cm`, `measure_to_half_cm`.
class RulerSpec extends DiagramSpec {
  const RulerSpec({
    required this.totalLength,
    required this.markedLength,
    required this.unitLabel,
    this.subdivisions = 1,
    this.marks = const [],
    this.barMark = DiagramMark.none,
  }) : assert(totalLength > 0, 'totalLength must be > 0'),
       assert(subdivisions >= 1, 'subdivisions must be >= 1'),
       assert(markedLength >= 1, 'markedLength must be >= 1'),
       assert(
         markedLength <= totalLength * subdivisions,
         'markedLength must fit within the ruler',
       );

  /// Total ruler length in *whole* units (e.g. 8 = an 8 cm ruler).
  final int totalLength;

  /// Length of the object shown above the ruler, in units of
  /// `1/subdivisions`. Display value is `markedLength / subdivisions`.
  final int markedLength;

  /// Unit label shown on the ruler, e.g. "in", "cm".
  final String unitLabel;

  /// `1` for whole-unit ticks only. `2` adds half ticks; `4` adds
  /// quarter ticks.
  final int subdivisions;

  /// Walk-through only: places along the ruler a step points at (where
  /// the bar starts, where it ends).
  final List<RulerMark> marks;

  /// Walk-through state of the object bar. [DiagramMark.asking] outlines
  /// each of its unit blocks in orange (count them); [DiagramMark.worked]
  /// outlines them in green.
  final DiagramMark barMark;
}

/// A place on a [RulerSpec] picked out during a walk-through: a line
/// dropped from the bar onto the ruler at [position] (in units of
/// `1/subdivisions`, like [RulerSpec.markedLength]). [DiagramMark.asking]
/// draws it dashed in orange; [DiagramMark.worked] draws it green and, on
/// a whole-unit tick, writes that tick's number in green.
class RulerMark {
  const RulerMark({required this.position, this.mark = DiagramMark.asking})
    : assert(position >= 0, 'position must be >= 0');

  final int position;
  final DiagramMark mark;
}

/// A picture graph (a.k.a. pictograph): one row per category, with a
/// horizontal row of icon glyphs whose count visualises that category's
/// value. The optional [scale] makes one icon represent multiple units
/// (so `bananas = 6` with `scale = 2` is drawn as 3 icons + a "Each
/// 🍌 = 2" key).
///
/// Used by `classify_count_categories`, `three_category_data`,
/// `picture_graph_read`, `scaled_picture_graph`.
class PictureGraphSpec extends DiagramSpec {
  const PictureGraphSpec({
    required this.title,
    required this.rowLabels,
    required this.values,
    required this.icons,
    this.scale = 1,
    this.rowMarks = const [],
    this.rowNotes = const [],
    this.keyMark = DiagramMark.none,
    this.footer = '',
    this.footerMark = DiagramMark.none,
  }) : assert(rowLabels.length == values.length, 'rows and values align'),
       assert(rowLabels.length == icons.length, 'rows and icons align'),
       assert(rowLabels.length >= 2, 'need at least 2 rows'),
       assert(scale > 0, 'scale must be > 0');

  /// Header above the graph, e.g. "Favorite fruit".
  final String title;

  /// Row labels shown to the left of each icon row.
  final List<String> rowLabels;

  /// Per-row category counts (in real units, not icons). Each value must
  /// be a non-negative multiple of [scale]; the renderer draws
  /// `value ~/ scale` icons in that row.
  final List<int> values;

  /// Per-row icon glyph (one per category, aligned with [rowLabels]).
  /// Typically Unicode emoji.
  final List<String> icons;

  /// "1 icon = $scale units". 1 for unscaled picture graphs (the K-G2
  /// case); >1 for scaled (G3 — `scaled_picture_graph`).
  final int scale;

  /// Walk-through state per row (aligned with [rowLabels]; empty = all
  /// [DiagramMark.none]). An asking row is boxed in orange, a worked row
  /// in green.
  final List<DiagramMark> rowMarks;

  /// Walk-through text at the end of each row (aligned with [rowLabels];
  /// an empty string or a missing entry draws nothing): `?` on the row
  /// being counted, the count on a worked row. When any row has a note the
  /// graph grows a narrow third column for them.
  final List<String> rowNotes;

  /// Walk-through state of the "Each picture = N" key under a scaled
  /// graph.
  final DiagramMark keyMark;

  /// One line of working under the graph (`7 − 3 = ?`, `4 × 5 = ?`), in
  /// [footerMark]'s color. Empty draws nothing.
  final String footer;
  final DiagramMark footerMark;
}

/// An infinite line on the coordinate plane, defined by two distinct
/// points. The renderer extrapolates to the visible plot rect.
class CoordinatePlaneLine {
  const CoordinatePlaneLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    this.style = CoordinatePlaneLineStyle.solid,
  }) : assert(
         x1 != x2 || y1 != y2,
         'a line needs two distinct points',
       );

  final num x1;
  final num y1;
  final num x2;
  final num y2;
  final CoordinatePlaneLineStyle style;
}

/// Visual style for a [CoordinatePlaneLine].
enum CoordinatePlaneLineStyle {
  /// Bold solid stroke in the primary colour. Default — used for
  /// graphed equations.
  solid,

  /// Dashed stroke in a secondary colour. Used for "best-fit" overlays
  /// on scatter plots so the line reads as suggested rather than canonical.
  dashed,
}

/// A closed polygon drawn on the coordinate plane. Vertices are
/// connected in order and the polygon is auto-closed (last → first).
/// Used by `polygon_on_coordinate_plane` and the `transformations_*`
/// family (preimage = solid; image = dashed).
class CoordinatePlanePolygon {
  const CoordinatePlanePolygon({
    required this.vertices,
    this.style = CoordinatePlanePolygonStyle.solid,
  }) : assert(vertices.length >= 3, 'polygon needs ≥ 3 vertices');

  final List<CoordinatePlanePoint> vertices;
  final CoordinatePlanePolygonStyle style;
}

/// Visual style for a [CoordinatePlanePolygon].
enum CoordinatePlanePolygonStyle {
  /// Solid translucent fill + crisp outline in the primary colour.
  /// Use for the preimage / current shape.
  solid,

  /// Dashed outline in a secondary colour, no fill. Use for the image
  /// of a transformation so the eye reads it as "the result".
  dashed,
}

/// One labelled wedge in an [AngleSpec]: the arc lives between rays
/// `rayIndex` and `rayIndex + 1` (mod `rayAnglesDeg.length`), and shows
/// [label] inside the arc.
class AngleWedgeLabel {
  const AngleWedgeLabel({
    required this.rayIndex,
    required this.label,
    this.toRayIndex,
    this.mark = DiagramMark.none,
  }) : assert(rayIndex >= 0, 'rayIndex must be >= 0');

  final int rayIndex;
  final String label;

  /// The ray the arc ends at, when it is not the next one: an arc over
  /// several wedges (the whole straight line, both parts of a split
  /// angle). Drawn further out than the single wedges so it reads as
  /// "all of this together". Null means `rayIndex + 1`.
  final int? toRayIndex;

  /// Walk-through state of the wedge: its arc and label take the asking
  /// or worked color, and the label sits on a chip.
  final DiagramMark mark;
}

/// A figure made of rays emerging from a single vertex, with optional
/// labels inside the wedges between consecutive rays. Covers most basic
/// angle questions: single labelled angle (rays at 2 directions), two
/// adjacent angles (3 rays), and two intersecting lines (4 rays).
///
/// Ray directions are in degrees, with 0° pointing east and CCW positive
/// (so 90° points north). Rays are drawn in `rayAnglesDeg` order; wedge i
/// is the arc from ray i to ray i+1 (no wrap-around wedge unless one is
/// explicitly emitted by repeating the first ray index in [wedgeLabels]).
class AngleSpec extends DiagramSpec {
  const AngleSpec({
    required this.rayAnglesDeg,
    this.wedgeLabels = const [],
  }) : assert(rayAnglesDeg.length >= 2, 'need at least 2 rays');

  final List<int> rayAnglesDeg;
  final List<AngleWedgeLabel> wedgeLabels;
}

/// A triangle with three vertices and a label placed inside the angle at
/// each vertex (e.g. "35°", "?", or "x°"). Vertex positions are computed
/// by the renderer; the spec only constrains the *appearance* of the
/// triangle (size class) so kids see a triangle that's visibly scalene
/// vs. isoceles when the angle measures warrant it.
///
/// Used by `triangle_angle_sum` and `exterior_angle_triangle`. For
/// exterior-angle questions, the third angle's label is `"?"` and the
/// generator pairs the diagram with a prompt about the exterior angle.
class TriangleAnglesSpec extends DiagramSpec {
  const TriangleAnglesSpec({
    required this.angleDegA,
    required this.angleDegB,
    required this.angleDegC,
    required this.labelA,
    required this.labelB,
    required this.labelC,
    this.showExteriorAtC = false,
    this.exteriorLabelC,
    this.markA = DiagramMark.none,
    this.markB = DiagramMark.none,
    this.markC = DiagramMark.none,
    this.exteriorMarkC = DiagramMark.none,
    this.caption,
    this.captionMark = DiagramMark.worked,
  }) : assert(
         angleDegA > 0 && angleDegB > 0 && angleDegC > 0,
         'all three interior angles must be positive',
       ),
       assert(
         angleDegA + angleDegB + angleDegC == 180,
         'interior angles must sum to 180°',
       );

  /// Interior angle at vertex A, B, C (in degrees). Sum must be 180°.
  /// Drives the *shape* of the rendered triangle.
  final int angleDegA;
  final int angleDegB;
  final int angleDegC;

  /// Labels shown inside each vertex's interior angle. Typically the
  /// numeric measure with a degree sign, or `"?"` for the unknown.
  final String labelA;
  final String labelB;
  final String labelC;

  /// If true, the renderer draws a dashed extension of one side past
  /// vertex C and marks the exterior wedge — used by
  /// `exterior_angle_triangle`.
  final bool showExteriorAtC;

  /// Label drawn inside the exterior wedge at C (between side CA and the
  /// dashed extension), e.g. `"?"` when the exterior angle is the unknown.
  /// Only rendered when [showExteriorAtC] is true.
  final String? exteriorLabelC;

  /// Walk-through state of the interior angle at A, B, C: an arc in the
  /// corner and the label on a chip, in the asking or worked color.
  final DiagramMark markA;
  final DiagramMark markB;
  final DiagramMark markC;

  /// Walk-through state of the exterior angle at C.
  final DiagramMark exteriorMarkC;

  /// One short line under the triangle for something that belongs to the
  /// whole figure rather than one corner (`A + B + C = 180°`). Only used
  /// in walk-throughs; the triangle is drawn a little smaller to make
  /// room for it.
  final String? caption;

  /// Color of the [caption]: asking or worked.
  final DiagramMark captionMark;
}

/// A place on a [SketchSpec]. Units are free (the widget fits the whole
/// figure to its space); y grows upward.
class SketchPoint {
  const SketchPoint(this.x, this.y);

  final double x;
  final double y;
}

/// A closed shape of three or more corners on a [SketchSpec], in its
/// [mark]'s color.
class SketchShape {
  const SketchShape(
    this.points, {
    this.mark = DiagramMark.none,
    this.filled = true,
    this.dashed = false,
  });

  final List<SketchPoint> points;
  final DiagramMark mark;
  final bool filled;

  /// Outline drawn dashed: a copy, or the place a piece will go.
  final bool dashed;
}

/// A straight line on a [SketchSpec], on top of the shapes.
class SketchLine {
  const SketchLine(
    this.from,
    this.to, {
    this.mark = DiagramMark.none,
    this.dashed = false,
    this.arrow = false,
  });

  final SketchPoint from;
  final SketchPoint to;
  final DiagramMark mark;
  final bool dashed;

  /// An arrowhead at [to] (a piece being moved).
  final bool arrow;
}

/// An angle on a [SketchSpec]: an arc around [at] from [startDeg]
/// (0 = right, counterclockwise) over [sweepDeg], with its [label].
class SketchAngle {
  const SketchAngle({
    required this.at,
    required this.startDeg,
    required this.sweepDeg,
    required this.label,
    this.mark = DiagramMark.none,
  });

  final SketchPoint at;
  final int startDeg;
  final int sweepDeg;
  final String label;
  final DiagramMark mark;
}

/// Which side of its place a [SketchLabel] is written on.
enum SketchSide { above, below, left, right }

/// A number written beside a place on a [SketchSpec].
class SketchLabel {
  const SketchLabel(
    this.text,
    this.at, {
    required this.side,
    this.mark = DiagramMark.none,
  });

  final String text;
  final SketchPoint at;
  final SketchSide side;
  final DiagramMark mark;
}

/// A plain geometry drawing put together from shapes, lines, angles and
/// labels, with lines of working under it: the walk-through picture of
/// questions that are asked in words only (`area_triangle`,
/// `area_parallelogram`, `area_trapezoid`, `parallel_lines_transversal`).
class SketchSpec extends DiagramSpec {
  const SketchSpec({
    this.shapes = const [],
    this.lines = const [],
    this.angles = const [],
    this.labels = const [],
    this.caption = const [],
  });

  final List<SketchShape> shapes;
  final List<SketchLine> lines;
  final List<SketchAngle> angles;
  final List<SketchLabel> labels;

  /// Lines of working under the drawing, as on a [WorkBoardSpec].
  final List<WorkLine> caption;
}

/// A 2-D coordinate plane spanning `[minX, maxX] × [minY, maxY]` (inclusive
/// integer ranges), with a grid at every integer step, labelled axes, and
/// zero or more marked points or lines. Covers both first-quadrant
/// (`minX = minY = 0`) and four-quadrant (`minX, minY < 0`) flavours.
/// What kind of figure a [ShapeSpec] renders. Splits 2D polygons by name
/// (so a triangle is its own kind) and gives 3D solids schematic
/// outlines. The renderer is expected to draw each kind at a single
/// canonical orientation so kids can tell two squares from a square +
/// rectangle (e.g. rectangle is always wider than tall).
enum ShapeKind {
  // 2D — closed curves
  circle,
  // 2D — triangles by shape
  triangleRight,
  triangleEquilateral,
  triangleIsosceles,
  triangleScalene,
  // 2D — quadrilaterals
  square,
  rectangle,
  parallelogram,
  rhombus,
  trapezoid,
  // 2D — regular polygons (≥ 5 sides)
  pentagon,
  hexagon,
  octagon,
  // 3D — schematic outlines
  cube,
  sphere,
  cylinder,
  cone
  ;

  /// Number of straight sides (0 for circle / sphere). Triangles = 3,
  /// quads = 4, etc. For 3D solids, returns the number of *visible*
  /// straight edges so the value can be used as a "how many sides /
  /// faces" answer — but most generators only ask about the 2D kinds.
  int get sideCount {
    switch (this) {
      case ShapeKind.circle:
      case ShapeKind.sphere:
        return 0;
      case ShapeKind.triangleRight:
      case ShapeKind.triangleEquilateral:
      case ShapeKind.triangleIsosceles:
      case ShapeKind.triangleScalene:
        return 3;
      case ShapeKind.square:
      case ShapeKind.rectangle:
      case ShapeKind.parallelogram:
      case ShapeKind.rhombus:
      case ShapeKind.trapezoid:
        return 4;
      case ShapeKind.pentagon:
        return 5;
      case ShapeKind.hexagon:
        return 6;
      case ShapeKind.octagon:
        return 8;
      case ShapeKind.cube:
      case ShapeKind.cylinder:
      case ShapeKind.cone:
        // Not meaningful as a side count — leave to specific generators.
        return -1;
    }
  }

  /// Kid-friendly display name. Triangles collapse to "triangle" so
  /// `identify_shape_2d` keeps a small answer pool; specialised
  /// generators (e.g. `triangleRight`) can override the prompt as
  /// needed.
  String get displayName {
    switch (this) {
      case ShapeKind.circle:
        return 'circle';
      case ShapeKind.triangleRight:
      case ShapeKind.triangleEquilateral:
      case ShapeKind.triangleIsosceles:
      case ShapeKind.triangleScalene:
        return 'triangle';
      case ShapeKind.square:
        return 'square';
      case ShapeKind.rectangle:
        return 'rectangle';
      case ShapeKind.parallelogram:
        return 'parallelogram';
      case ShapeKind.rhombus:
        return 'rhombus';
      case ShapeKind.trapezoid:
        return 'trapezoid';
      case ShapeKind.pentagon:
        return 'pentagon';
      case ShapeKind.hexagon:
        return 'hexagon';
      case ShapeKind.octagon:
        return 'octagon';
      case ShapeKind.cube:
        return 'cube';
      case ShapeKind.sphere:
        return 'sphere';
      case ShapeKind.cylinder:
        return 'cylinder';
      case ShapeKind.cone:
        return 'cone';
    }
  }

  /// True for the 3D solids (cube/sphere/cylinder/cone). 2D shapes
  /// return false.
  bool get is3D {
    switch (this) {
      case ShapeKind.cube:
      case ShapeKind.sphere:
      case ShapeKind.cylinder:
      case ShapeKind.cone:
        return true;
      case ShapeKind.circle:
      case ShapeKind.triangleRight:
      case ShapeKind.triangleEquilateral:
      case ShapeKind.triangleIsosceles:
      case ShapeKind.triangleScalene:
      case ShapeKind.square:
      case ShapeKind.rectangle:
      case ShapeKind.parallelogram:
      case ShapeKind.rhombus:
      case ShapeKind.trapezoid:
      case ShapeKind.pentagon:
      case ShapeKind.hexagon:
      case ShapeKind.octagon:
        return false;
    }
  }
}

/// A spinner divided into equal sectors. Each entry in [sectors]
/// represents one sector and carries the color label that appears
/// on the wedge. Sectors with the same color name are filled with
/// the same paint. Used by probability generators.
class SpinnerSpec extends DiagramSpec {
  const SpinnerSpec({
    required this.sectors,
    this.count = DiagramMark.none,
    this.countOnly,
  }) : assert(sectors.length >= 2, 'spinner needs at least 2 sectors');

  /// The color label for each sector. e.g. `['red', 'red', 'blue']`
  /// means 3 equal sectors, 2 red and 1 blue.
  final List<String> sectors;

  /// Walk-through only: when not [DiagramMark.none], the sectors being
  /// counted are outlined in the mark's color and numbered 1, 2, 3…, and
  /// the rest are dimmed.
  final DiagramMark count;

  /// Which sectors [count] counts: those with this label, or all of them
  /// when null.
  final String? countOnly;
}

/// A circle drawn at a fixed canonical size with optional radius
/// and diameter markings + numeric labels. Used by
/// `circle_circumference` and `area_circle`.
class CircleSpec extends DiagramSpec {
  const CircleSpec({
    required this.radius,
    this.showRadius = true,
    this.showDiameter = false,
    this.radiusMark = DiagramMark.none,
    this.diameterMark = DiagramMark.none,
    this.rimMark = DiagramMark.none,
    this.insideMark = DiagramMark.none,
    this.workedNote,
  }) : assert(radius >= 1, 'radius must be >= 1');

  /// The numeric radius value to label on the diagram. Visual size of
  /// the circle is normalized by the widget — the label is what the
  /// kid uses for arithmetic.
  final int radius;

  /// If true, draw a radius line from the centre to the boundary and
  /// label it with the value.
  final bool showRadius;

  /// If true, draw a diameter line through the centre and label it
  /// with 2·radius.
  final bool showDiameter;

  /// Walk-through state of the radius line and its label.
  final DiagramMark radiusMark;

  /// Walk-through only: draws the line all the way across, whatever
  /// [showDiameter] says. [DiagramMark.asking] labels it `d = ?`,
  /// [DiagramMark.worked] `d = 2·radius`.
  final DiagramMark diameterMark;

  /// Walk-through state of the edge of the circle (the circumference).
  final DiagramMark rimMark;

  /// Walk-through state of the space inside the circle (the area).
  final DiagramMark insideMark;

  /// Walk-through only: something an earlier step worked out that has no
  /// line of its own (`r × r = 25`), written in green in the lower half.
  final String? workedNote;
}

/// A 3D rectangular prism (length × width × height) drawn in
/// isometric outline. Used by `volume_unit_cubes`,
/// `pythagorean_apply_3d`, and other generators that benefit from
/// seeing labelled dimensions on a 3D figure.
class Box3DSpec extends DiagramSpec {
  const Box3DSpec({
    required this.length,
    required this.width,
    required this.height,
    this.showUnitGrid = false,
    this.showDimensionLabels = true,
    this.lengthMark = DiagramMark.none,
    this.widthMark = DiagramMark.none,
    this.heightMark = DiagramMark.none,
    this.topLayerMark = DiagramMark.none,
    this.topLayerLabel,
    this.diagonalMark = DiagramMark.none,
    this.diagonalLabel,
    this.caption = const [],
  }) : assert(length >= 1, 'length must be >= 1'),
       assert(width >= 1, 'width must be >= 1'),
       assert(height >= 1, 'height must be >= 1');

  final int length;
  final int width;
  final int height;

  /// If true, draws gridlines on each visible face so unit cubes are
  /// visible — used by `volume_unit_cubes`.
  final bool showUnitGrid;

  /// If true, labels the three visible edges with their integer
  /// values (l, w, h).
  final bool showDimensionLabels;

  /// Walk-through state of the labelled bottom-front edge (the length)
  /// and its number.
  final DiagramMark lengthMark;

  /// Walk-through state of the labelled edge going back (the width) and
  /// its number.
  final DiagramMark widthMark;

  /// Walk-through state of the labelled upright edge (the height) and its
  /// number.
  final DiagramMark heightMark;

  /// Walk-through state of the top layer of unit cubes: the top face and
  /// the top row of the two side faces are washed and outlined.
  final DiagramMark topLayerMark;

  /// Written on the top face when [topLayerMark] is set: the number of
  /// cubes in the layer once it is worked out.
  final String? topLayerLabel;

  /// Walk-through only: draws the dashed diagonal through the inside of
  /// the box, from the front bottom left corner to the back top right.
  final DiagramMark diagonalMark;

  /// Written beside the middle of the diagonal when [diagonalMark] is set
  /// (`?`, then its length).
  final String? diagonalLabel;

  /// Walk-through only: one line of working under the box, built up step
  /// by step (`9`, ` + `, `4²`, ...). Each piece is drawn in its mark's
  /// color; the pieces are joined as written.
  final List<WorkLine> caption;
}

/// An unfolded cube net: 6 connected square faces in the canonical
/// "plus / cross" layout. Used by `surface_area_from_net`.
class Net3DSpec extends DiagramSpec {
  const Net3DSpec({
    required this.edgeLength,
    this.faceMarks = const [],
    this.faceLabels = const [],
    this.labelMarks = const [],
  }) : assert(edgeLength >= 1, 'edgeLength must be >= 1'),
       assert(
         faceMarks.length == 0 || faceMarks.length == 6,
         'faceMarks is empty or one per face',
       ),
       assert(
         faceLabels.length == 0 || faceLabels.length == 6,
         'faceLabels is empty or one per face',
       ),
       assert(
         labelMarks.length == 0 || labelMarks.length == 6,
         'labelMarks is empty or one per face',
       );

  /// Edge length of the cube. Each of the 6 net squares is this size
  /// (written beside two edges of the left face so the kid sees the scale).
  final int edgeLength;

  /// Walk-through state of each face, in the order top, left, front,
  /// right, back, bottom. Empty outside a walk-through.
  final List<DiagramMark> faceMarks;

  /// Walk-through only: what is written in the middle of each face (`?`,
  /// then its area), in the same order as [faceMarks] and in that face's
  /// mark color. An empty string leaves the face blank.
  final List<String> faceLabels;

  /// Walk-through only: the color of each face's label where it differs
  /// from the face's own mark (an area already found stays green while
  /// every face is asked about). Empty means each label follows its face.
  final List<DiagramMark> labelMarks;
}

/// What kind of one-dimensional figure to draw in a [LineFigureSpec].
/// `line` extends infinitely both ways (arrows on each end); `ray`
/// extends one way (arrow on one end, endpoint dot on the other);
/// `segment` is bounded (endpoint dots on both ends).
enum LineFigureKind {
  line,
  ray,
  segment,
  parallelLines,
  perpendicularLines,
  intersectingLines
  ;

  String get displayName {
    switch (this) {
      case LineFigureKind.line:
        return 'line';
      case LineFigureKind.ray:
        return 'ray';
      case LineFigureKind.segment:
        return 'line segment';
      case LineFigureKind.parallelLines:
        return 'parallel';
      case LineFigureKind.perpendicularLines:
        return 'perpendicular';
      case LineFigureKind.intersectingLines:
        return 'intersecting';
    }
  }
}

/// A schematic figure showing a line / ray / segment, or a pair of
/// two lines in one of three relationships (parallel / perpendicular
/// / intersecting). Used by `identify_lines_rays_segments` and
/// `parallel_perpendicular_lines`.
class LineFigureSpec extends DiagramSpec {
  const LineFigureSpec({
    required this.kind,
    this.endsMark = DiagramMark.none,
    this.linesMark = DiagramMark.none,
    this.crossingMark = DiagramMark.none,
    this.gapMark = DiagramMark.none,
  });

  final LineFigureKind kind;

  /// Walk-through state of the two ends of a single line, ray or segment:
  /// a ring around each end (is there a dot or an arrow?).
  final DiagramMark endsMark;

  /// Walk-through state of a pair of lines: both drawn in the mark's
  /// color.
  final DiagramMark linesMark;

  /// Walk-through state of the point where a pair of lines cross.
  /// [DiagramMark.asking] lays a square corner there to test the angle (it
  /// fits a right angle and no other); [DiagramMark.worked] draws what was
  /// found, a right-angle square or an arc.
  final DiagramMark crossingMark;

  /// Walk-through state of the gap between two parallel lines: the gap
  /// measured in two places, to show it stays the same.
  final DiagramMark gapMark;
}

/// Two horizontal "tape" bars stacked vertically: the top bar is
/// split into [topUnits] equal-width unit boxes, the bottom bar into
/// [bottomUnits], both using the same unit size so the kid sees the
/// a:b ratio as the relative bar lengths.
///
/// Used by `ratio_table` and (optionally) by other proportional-
/// reasoning generators.
class TapeDiagramSpec extends DiagramSpec {
  const TapeDiagramSpec({
    required this.topUnits,
    required this.bottomUnits,
    this.topLabel,
    this.bottomLabel,
    this.topMark = DiagramMark.none,
    this.bottomMark = DiagramMark.none,
    this.topNote,
    this.bottomNote,
  }) : assert(topUnits >= 1, 'topUnits must be >= 1'),
       assert(bottomUnits >= 1, 'bottomUnits must be >= 1');

  final int topUnits;
  final int bottomUnits;
  final String? topLabel;
  final String? bottomLabel;

  /// Walk-through state of each bar: outlined in the mark's color, with
  /// its note written after the bar's label.
  final DiagramMark topMark;
  final DiagramMark bottomMark;

  /// What a walk-through writes after a bar's label: the count asked for
  /// or found (`?`, `9`), or the scaling (`2 × ? = 10`, `5 × 4 = ?`).
  final String? topNote;
  final String? bottomNote;
}

/// Two parallel number lines stacked vertically with corresponding
/// tick positions: position `i` on the top line corresponds to
/// position `i` on the bottom line. Used to visualise a proportional
/// relationship between two quantities (e.g. "for every 2 scoops of
/// flour, you need 5 scoops of sugar").
///
/// Used by `double_number_line` and (optionally) other ratio /
/// proportional-reasoning generators.
class DoubleNumberLineSpec extends DiagramSpec {
  const DoubleNumberLineSpec({
    required this.topValues,
    required this.bottomValues,
    this.topLabel,
    this.bottomLabel,
    this.bottomBlankIndex,
    this.bottomHopMark = DiagramMark.none,
    this.bottomHopLabel,
    this.bottomBlankMark = DiagramMark.none,
  });

  /// Tick values along the top line (left-to-right, including 0 at
  /// position 0 by convention).
  final List<int> topValues;

  /// Tick values along the bottom line, same length as [topValues].
  final List<int> bottomValues;

  final String? topLabel;
  final String? bottomLabel;

  /// When set, the bottom label at this index renders as "?" instead of
  /// its value — the tick being asked about. Keeps the asked pair ON the
  /// diagram (so the structure is readable) without printing the answer.
  final int? bottomBlankIndex;

  /// Walk-through state of the step from one bottom value to the next:
  /// an arc over each gap of the bottom line, with [bottomHopLabel]
  /// (`+?`, `+5`) on it.
  final DiagramMark bottomHopMark;
  final String? bottomHopLabel;

  /// Walk-through state of the `?` at [bottomBlankIndex].
  final DiagramMark bottomBlankMark;
}

/// Base-ten place-value blocks: a count of hundreds (10×10 flat),
/// tens (1×10 rod), and ones (1×1 unit cube). The renderer draws each
/// in canonical Diene's-blocks form so kids see place value as
/// physical magnitude.
///
/// Used by `teen_numbers_as_ten_plus` and (optionally) by 2- and
/// 3-digit place-value generators when they want a concrete picture.
class BaseTenBlocksSpec extends DiagramSpec {
  const BaseTenBlocksSpec({
    this.hundreds = 0,
    this.tens = 0,
    this.ones = 0,
    this.hundredsMark = DiagramMark.none,
    this.tensMark = DiagramMark.none,
    this.onesMark = DiagramMark.none,
    this.hundredsLabel,
    this.tensLabel,
    this.onesLabel,
    this.tensCrossed = 0,
  }) : assert(hundreds >= 0, 'hundreds must be >= 0'),
       assert(tens >= 0, 'tens must be >= 0'),
       assert(ones >= 0, 'ones must be >= 0'),
       assert(
         tensCrossed >= 0 && tensCrossed <= tens,
         'tensCrossed must be in 0..tens',
       );

  final int hundreds;
  final int tens;
  final int ones;

  /// Walk-through state of each kind of block: all the flats, all the
  /// rods, all the unit cubes.
  final DiagramMark hundredsMark;
  final DiagramMark tensMark;
  final DiagramMark onesMark;

  /// Walk-through only: what is written under each kind of block (`?`,
  /// then the count the kid found), in that kind's mark color.
  final String? hundredsLabel;
  final String? tensLabel;
  final String? onesLabel;

  /// Walk-through only: how many of the [tens] rods, the last ones, are
  /// taken away: drawn faded and crossed out.
  final int tensCrossed;
}

/// A schematic 2D or 3D figure used by shape-recognition, polygon-
/// classification, and basic geometry generators. Drawn outline-only at
/// a canonical orientation so kids can tell shape kinds apart at a
/// glance (e.g. rectangle is wider than tall; trapezoid is shown with
/// the longer base on the bottom).
///
/// Used by `identify_shape_2d`, `identify_shape_3d`,
/// `shape_attributes_basic`, `identify_polygons`.
class ShapeSpec extends DiagramSpec {
  const ShapeSpec({
    required this.kind,
    this.label,
    this.showRightAngleMark = false,
    this.showHalvingCut = false,
    this.sideMarks = const [],
    this.sideLabels = const [],
    this.cornerMarks = const [],
    this.folds = const [],
    this.outlineMark = DiagramMark.none,
    this.faceMark = DiagramMark.none,
    this.pieceMark = DiagramMark.none,
    this.sliceMark = DiagramMark.none,
    this.cornerUp = false,
  });

  final ShapeKind kind;

  /// Optional text label drawn near the figure (e.g. "A" for a labelled
  /// triangle, or a measurement like "5 cm"). Not used by the first
  /// shape generators but available for later geometry questions.
  final String? label;

  /// If true on a right triangle, draws the small square symbol at the
  /// right-angle vertex.
  final bool showRightAngleMark;

  /// If true, draws a dashed line cutting the shape into two equal pieces
  /// (`compose_shapes`): a square along its diagonal, a rectangle (drawn
  /// 2:1, so each half is a square) down the middle, a rhombus between its
  /// side corners, a hexagon through its top and bottom corners.
  final bool showHalvingCut;

  // ── Walk-through states (polygons only, unless noted) ──────────────────
  //
  // Corners are numbered in the order the widget draws them, and side `i`
  // runs from corner `i` to the next one:
  //   triangles      bottom-left, bottom-right, top
  //   square, rectangle, parallelogram, trapezoid
  //                  top-left, top-right, bottom-right, bottom-left
  //   rhombus        top, right, bottom, left
  //   pentagon, hexagon   the top corner, then clockwise
  //   octagon        the left end of the top side, then clockwise
  // A shorter list leaves the remaining sides or corners unmarked.

  /// Per side: drawn thick in the mark's color.
  final List<DiagramMark> sideMarks;

  /// Per side: a short text beside it (a count `1`, `2`, `3`, or a measured
  /// length), in the color of that side's mark. Null or missing for none.
  final List<String?> sideLabels;

  /// Per corner. [DiagramMark.asking] lays a square corner in it to test
  /// the angle (it fits a right angle exactly and no other);
  /// [DiagramMark.worked] draws what was found, a right-angle square or an
  /// arc.
  final List<DiagramMark> cornerMarks;

  /// Fold lines tried or found on the shape (`line_of_symmetry`).
  final List<ShapeFold> folds;

  /// The whole outline of a circle or a sphere in the mark's color.
  final DiagramMark outlineMark;

  /// The flat faces of a solid in the mark's color: the front face of a
  /// cube, both ends of a cylinder, the base of a cone.
  final DiagramMark faceMark;

  /// One of the two pieces of a shape drawn with [showHalvingCut], washed
  /// and outlined in the mark's color, cut included.
  final DiagramMark pieceMark;

  /// The flat cut made by slicing a solid straight across its middle, in
  /// the mark's color.
  final DiagramMark sliceMark;

  /// If true, a square or an octagon stands on a corner, as the Polygon
  /// widget draws every regular polygon (see [PolygonSpec]). Its corners
  /// are then numbered from the top one, clockwise.
  final bool cornerUp;
}

/// A fold line across a polygon drawn by [ShapeSpec], dashed, from one
/// point of its outline to another. The outline's points are numbered
/// around the shape: point `2i` is corner `i` and point `2i + 1` is the
/// middle of side `i` (see the corner order on [ShapeSpec]).
class ShapeFold {
  const ShapeFold(
    this.from,
    this.to, {
    this.mark = DiagramMark.asking,
    this.showFolded = false,
    this.label,
  });

  final int from;
  final int to;

  /// A short text at the [from] end of the line (its number, when several
  /// fold lines are to be counted).
  final String? label;

  /// The line's color; [DiagramMark.none] draws it dark.
  final DiagramMark mark;

  /// If true, also draws one half folded over the line onto the other, so
  /// the kid sees whether the two halves match.
  final bool showFolded;
}

/// The side lengths the Shape widget draws each quadrilateral with, in
/// made-up whole units and in side order (see [ShapeSpec]). A walk-through
/// writes them on the sides so "are all sides the same length?" can be
/// read off the picture.
const Map<ShapeKind, List<int>> kShapeSideUnits = {
  ShapeKind.square: [4, 4, 4, 4],
  ShapeKind.rectangle: [5, 3, 5, 3],
  ShapeKind.parallelogram: [4, 3, 4, 3],
  ShapeKind.rhombus: [4, 4, 4, 4],
  ShapeKind.trapezoid: [3, 3, 5, 3],
};

/// Operation supported by [ColumnArithmeticSpec]. Subtraction renders
/// borrows below the relevant column instead of carries above it.
/// Multiplication stacks the two factors like a sum; division draws the
/// long-division "house" (`divisor ⟌ dividend`, operands in that order:
/// dividend first, divisor second) with the quotient row above it.
enum ColumnArithmeticOp { add, sub, mul, div }

/// Stacked multi-digit arithmetic in column form, with optional small
/// carry / borrow digits above each column. Serves two roles:
///
/// * **As the question** — [result] is null, so the answer row renders a
///   `?`. Multi-digit ± is set out this way because the place values have
///   to line up before a kid can add or subtract them column by column;
///   an inline `358 + 274 = ?` makes them do that alignment in their head.
/// * **As the post-mortem** — [result] is the computed answer, and
///   [carries] show the regrouping that produced it.
///
/// Operands are written top-down in the order given; the operator
/// symbol sits to the left of the last operand. A horizontal rule
/// separates operands from [result].
class ColumnArithmeticSpec extends DiagramSpec {
  const ColumnArithmeticSpec({
    required this.operands,
    required this.op,
    required this.result,
    this.carries = const [],
    this.highlightPlace,
    this.workedResult = const {},
    this.entryCells = const [],
    this.regrouped = const {},
    this.askingDigits = const [],
    this.workLines = const [],
    this.notes = const [],
  }) : assert(operands.length >= 2, 'need at least 2 operands'),
       assert(
         result == null || result >= 0,
         'negative results are out of v1 scope',
       );

  /// Operands, top-to-bottom. All non-negative.
  final List<int> operands;

  final ColumnArithmeticOp op;

  /// The computed result (a + b or a − b), or null to leave the answer
  /// row blank — the column *is* the question and the kid supplies it.
  final int? result;

  /// Small annotation digits to render *above* each column. Index 0 is
  /// the ones place; index 1 the tens, etc. Zero or omitted entries
  /// render nothing. For addition these are carry-ins to the column;
  /// for subtraction the widget renders them as small "borrow" marks.
  final List<int> carries;

  /// Walk-through: the column being worked on (0 = ones), washed in the
  /// highlight color from the carry row down to the result.
  final int? highlightPlace;

  /// Walk-through: result digits the kid has already written, by place
  /// (0 = ones), drawn in green under the rule while [result] is still
  /// null. The carries they wrote go in [carries] as usual.
  final Map<int, int> workedResult;

  /// Walk-through: boxes the current step is typed into, in typing order
  /// (for the ones column of a sum with a carry: the carry above the
  /// tens, then the digit under the ones — "13" as you would say it). The
  /// step's answer has one character per cell.
  final List<ColumnCell> entryCells;

  /// Walk-through, subtraction: what the top number's columns have become
  /// after regrouping, by place (0 = ones). The value is written small
  /// above the column (`12` above the ones, `4` above the tens) and the
  /// digit under it is struck through.
  final Map<int, int> regrouped;

  /// Walk-through: single digits of the operands the step is about,
  /// washed in the asking color (the digit being multiplied by, the part
  /// of the dividend being divided).
  final List<ColumnDigit> askingDigits;

  /// Walk-through: the written working so far. For multiplication, the
  /// rows under the rule (the partial products, then the total); for
  /// division, the rows under the dividend (what is subtracted, what is
  /// left with the next digit brought down).
  final List<ColumnWorkLine> workLines;

  /// Walk-through, division: facts to lean on (`5 × 68 = 340`), written
  /// small under the house, two to a row.
  final List<String> notes;
}

/// One digit of an operand of a [ColumnArithmeticSpec]: which operand
/// (0 = the top one, or the dividend) and its place (0 = ones).
class ColumnDigit {
  const ColumnDigit(this.operand, this.place);

  final int operand;
  final int place;
}

/// One row of written working on a [ColumnArithmeticSpec].
class ColumnWorkLine {
  const ColumnWorkLine(
    this.digits, {
    this.place = 0,
    this.mark = DiagramMark.worked,
    this.sign,
  });

  /// The row's characters, the last one sitting in column [place]. A `?`
  /// among digits is drawn as an empty box in the asking color (a digit
  /// still to be found); alone on its row it is one box as wide as the
  /// row (a whole number to be found). A space is an empty column, and
  /// leading spaces keep the figure as wide as it will get.
  final String digits;

  /// The place (0 = ones) of the last character.
  final int place;

  /// Green for working already done, orange for the number the step asks
  /// about.
  final DiagramMark mark;

  /// `−` or `+` written in front of the row, with a rule drawn under it.
  final String? sign;
}

/// A row of a [ColumnArithmeticSpec] that can hold an entry box.
enum ColumnRow {
  /// The small digits above the operands.
  carry,

  /// Under the rule. On the division house, the quotient above the bar.
  result,

  /// A new row at the bottom of the written working
  /// ([ColumnArithmeticSpec.workLines]).
  work,
}

/// One box on column arithmetic: [row] and place value (0 = ones).
class ColumnCell {
  const ColumnCell(this.row, this.place);

  final ColumnRow row;
  final int place;
}

/// One point on a [ScatterPlotSpec]. Parallel to [CoordinatePlanePoint]
/// but without a per-point label — scatter plots show un-named dots.
class ScatterPlotPoint {
  const ScatterPlotPoint({
    required this.x,
    required this.y,
    this.mark = DiagramMark.none,
    this.label,
    this.ring = false,
    this.faint = false,
  });

  final int x;
  final int y;

  /// Walk-through state: the dot a step asks about (orange, ringed) or
  /// one already read (green).
  final DiagramMark mark;

  /// Text written beside the point during a walk-through (its
  /// coordinates, a letter, `?`), in the mark's color. Null draws none.
  final String? label;

  /// Draws an open ring instead of a filled dot: a place on the plot that
  /// is not one of the data points (a point picked on the line, where a
  /// dot should be).
  final bool ring;

  /// Draws the dot small and pale, under the walk-through stretches: a
  /// data dot that a step about the line of fit should not be counted to.
  final bool faint;
}

/// A horizontal or vertical stretch between two grid points of a
/// [ScatterPlotSpec], drawn during a walk-through: the run and the rise
/// between two points of the line (with [label]), or a guide up from an
/// x value (without).
class ScatterPlotSegment {
  const ScatterPlotSegment({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    this.mark = DiagramMark.asking,
    this.label,
  }) : assert(x1 == x2 || y1 == y2, 'a segment is horizontal or vertical');

  final int x1;
  final int y1;
  final int x2;
  final int y2;
  final DiagramMark mark;

  /// The value written beside the stretch (`?` while asked about).
  final String? label;
}

/// Dashed best-fit line anchored at two distinct points. Used by
/// `informal_line_of_fit` (G8) and `interpret_slope_intercept_data` (G8)
/// to overlay the trend on the scatter.
class ScatterPlotLineOfFit {
  const ScatterPlotLineOfFit({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    this.mark = DiagramMark.none,
    this.label,
    this.labelMark = DiagramMark.none,
  }) : assert(
         x1 != x2 || y1 != y2,
         'line-of-fit anchor points must differ',
       );

  final int x1;
  final int y1;
  final int x2;
  final int y2;

  /// Walk-through state of the line itself.
  final DiagramMark mark;

  /// The line's equation (or the working on it, `y = 28 + 8`), written in
  /// the emptiest corner of the plot during a walk-through.
  final String? label;

  /// Walk-through state of [label].
  final DiagramMark labelMark;
}

/// A scatter plot — a coordinate-plane variant tuned for displaying
/// (x, y) data points with optional axis labels and an optional dashed
/// best-fit line. Visually distinct from [CoordinatePlaneSpec]: lighter
/// grid, axis labels along the bottom and left, dots without per-point
/// letter labels.
///
/// Used by `scatter_plot_construct`, `scatter_plot_describe`,
/// `informal_line_of_fit`, `interpret_slope_intercept_data`.
class ScatterPlotSpec extends DiagramSpec {
  const ScatterPlotSpec({
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.points,
    this.lineOfFit,
    this.xAxisLabel,
    this.yAxisLabel,
    this.segments = const [],
    this.axisNames = false,
    this.yTickStep,
  }) : assert(maxX > minX, 'maxX must be > minX'),
       assert(maxY > minY, 'maxY must be > minY');

  final int minX;
  final int maxX;
  final int minY;
  final int maxY;
  final List<ScatterPlotPoint> points;

  /// Optional dashed line of best fit overlaid on the points.
  final ScatterPlotLineOfFit? lineOfFit;

  /// Optional axis label drawn below the x-axis (e.g. "Hours studied").
  final String? xAxisLabel;

  /// Optional axis label drawn to the left of the y-axis, rotated 90°
  /// (e.g. "Score").
  final String? yAxisLabel;

  /// Walk-through stretches drawn over the plot (rise, run, a guide).
  final List<ScatterPlotSegment> segments;

  /// Whether the axes carry their names, `x` and `y`, at their ends.
  final bool axisNames;

  /// Units between the numbers on the y axis. Null picks the closest ones
  /// that fit, so the same plot can be numbered differently on a taller
  /// screen; set it where a question and its steps share one scale.
  final int? yTickStep;
}

/// A regular polygon parameterized by side count. Distinct from
/// [ShapeSpec] (which carries a specific [ShapeKind] with a canonical
/// orientation): this is the bare "polygon with N sides" shape used by
/// `shape_attributes_basic` so the kid sees a clean regular figure to
/// count sides on. The widget always draws the polygon with one vertex
/// pointing up so triangles look like triangles regardless of N.
class PolygonSpec extends DiagramSpec {
  const PolygonSpec({required this.sides, this.label})
    : assert(sides >= 3 && sides <= 12, 'sides must be in [3, 12]');

  /// Number of sides (= number of vertices). 3 = triangle, 4 = square,
  /// 5 = pentagon, 6 = hexagon, 8 = octagon, etc.
  final int sides;

  /// Optional text label drawn below the figure.
  final String? label;
}

/// One row in a [LengthBarsSpec] — a labelled object with a measured length.
class LengthBar {
  const LengthBar({
    required this.label,
    required this.length,
    this.mark = DiagramMark.none,
  }) : assert(length >= 1, 'length must be >= 1');

  /// The object name (e.g. "the pencil", "rope A").
  final String label;

  /// The measured length in the chosen unit (positive integer).
  final int length;

  /// Walk-through state. [DiagramMark.asking] draws the bar and its value
  /// in orange (the lengths being compared); [DiagramMark.worked] draws
  /// them in green (the one the kid picked out).
  final DiagramMark mark;
}

/// A stack of horizontal bars whose widths are proportional to the
/// measured length of each labelled object. Used for the K-G1
/// length-/weight-comparison generators that previously surfaced the
/// values only in the prompt text.
class LengthBarsSpec extends DiagramSpec {
  const LengthBarsSpec({required this.bars, required this.unit})
    : assert(bars.length >= 2, 'need at least 2 bars'),
      assert(bars.length <= 5, 'too many bars to render legibly');

  final List<LengthBar> bars;

  /// The unit noun shown after each bar's value (e.g. `cm`, `metres`,
  /// `kilograms`, `grams`).
  final String unit;
}

/// Spatial relation between the subject and the reference object in a
/// [PositionalSceneSpec].
enum PositionRelation { above, below, beside, inside }

/// Two labelled boxes placed in a [relation] (above / below / beside /
/// inside). Used by `positional_words` so the K kid sees the scene
/// rather than parsing prepositional phrases out of the prompt.
class PositionalSceneSpec extends DiagramSpec {
  const PositionalSceneSpec({
    required this.subjectLabel,
    required this.referenceLabel,
    required this.relation,
    this.subjectMark = DiagramMark.none,
  });

  /// The object whose position is being asked about (e.g. "book").
  final String subjectLabel;

  /// The object the subject is positioned relative to (e.g. "table").
  final String referenceLabel;

  final PositionRelation relation;

  /// Walk-through state of the subject: a ring round it in the asking or
  /// worked color, so a step can point at the thing it is about.
  final DiagramMark subjectMark;
}

class CoordinatePlaneSpec extends DiagramSpec {
  const CoordinatePlaneSpec({
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    this.points = const [],
    this.lines = const [],
    this.polygons = const [],
    this.segments = const [],
    this.axisNames = false,
    this.footer = '',
    this.footerMark = DiagramMark.none,
  }) : assert(maxX > minX, 'maxX must be > minX'),
       assert(maxY > minY, 'maxY must be > minY');

  final int minX;
  final int maxX;
  final int minY;
  final int maxY;
  final List<CoordinatePlanePoint> points;

  /// Optional list of lines drawn on top of the grid. Each line is
  /// extrapolated to the visible plot rect.
  final List<CoordinatePlaneLine> lines;

  /// Optional list of closed polygons. Drawn beneath points and lines
  /// so labelled vertices remain visible.
  final List<CoordinatePlanePolygon> polygons;

  /// Walk-through only: marked stretches (rise, run) drawn over the lines.
  final List<CoordinatePlaneSegment> segments;

  /// Writes `x` and `y` at the ends of the two axes, for a question that
  /// talks about x-values and y-values.
  final bool axisNames;

  /// One line of working under the plane (`4² + 3² = 16 + ?`), in
  /// [footerMark]'s color. Empty draws nothing.
  final String footer;
  final DiagramMark footerMark;
}

/// One line of working on a [WorkBoardSpec]: a short piece of maths
/// (`6/8 + 1/8 = ?`, `rise = −4`, `12 × 3 = 36`).
class WorkLine {
  const WorkLine(this.text, {this.mark = DiagramMark.none});

  final String text;

  /// [DiagramMark.asking] for the line this step is about (write its
  /// unknown as `?`), [DiagramMark.worked] for a line an earlier step
  /// settled, [DiagramMark.none] for what the question gave.
  final DiagramMark mark;
}

/// The working of a problem that has no picture of its own, shown during a
/// guided walk-through (plan.md Phase 15): the problem on top, then one
/// line per thing worked out so far, then the line being asked about. It
/// is what a kid would have on paper at that point.
///
/// A word problem's walk-through needs its story on screen the whole time
/// (the step prompt replaces the question's): put it in [story], and name
/// in [storyHighlights] the pieces of it this step is about (`'17'`,
/// `'gives away'`), which are drawn in the asking color.
class WorkBoardSpec extends DiagramSpec {
  const WorkBoardSpec({
    this.lines = const [],
    this.story,
    this.storyHighlights = const [],
  }) : assert(lines.length <= 5, 'a work board holds at most 5 lines');

  final List<WorkLine> lines;
  final String? story;

  /// Exact substrings of [story] to highlight. Each is matched at its
  /// first whole-word occurrence.
  final List<String> storyHighlights;
}

/// The everyday things [ScaleSceneSpec] can draw, side view or top view.
enum SceneObject {
  bed,
  fork,
  crayon,
  swimmingPool,
  pictureBook,
  car,
  pencil,
  doorway,
  paperClip,
  schoolBus,
  notebookPaper,
  marker,
}

/// An everyday object drawn to scale beside something whose size a kid
/// knows: a grown-up for things measured in metres, a finger (1 cm wide)
/// for things measured in centimetres. It is the walk-through picture of
/// `estimate_length`, where there is nothing to work out, only a feel for
/// size to build.
///
/// [candidates] gives the size of each answer the question offers. When
/// the player has just picked a wrong one, the widget draws that size too,
/// at the same scale, so they see a 20 metre doorway for what it is.
class ScaleSceneSpec extends DiagramSpec {
  const ScaleSceneSpec({
    required this.object,
    required this.lengthCm,
    required this.candidates,
    this.tall = false,
    this.showRuler = false,
  });

  final SceneObject object;
  final int lengthCm;

  /// Answer text to its size in centimetres.
  final Map<String, int> candidates;

  /// Measured upright (a doorway) rather than along the ground.
  final bool tall;

  /// Whether a ruler runs along the object, in metres or centimetres.
  final bool showRuler;

  bool get inMetres => lengthCm >= 100;
}
