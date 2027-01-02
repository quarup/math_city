import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/diagrams/angle.dart';
import 'package:math_city/presentation/diagrams/area_grid.dart';
import 'package:math_city/presentation/diagrams/bar_chart.dart';
import 'package:math_city/presentation/diagrams/base_ten_blocks.dart';
import 'package:math_city/presentation/diagrams/box_3d.dart';
import 'package:math_city/presentation/diagrams/box_plot.dart';
import 'package:math_city/presentation/diagrams/circle.dart';
import 'package:math_city/presentation/diagrams/clock.dart';
import 'package:math_city/presentation/diagrams/column_arithmetic.dart';
import 'package:math_city/presentation/diagrams/coordinate_plane.dart';
import 'package:math_city/presentation/diagrams/dot_plot.dart';
import 'package:math_city/presentation/diagrams/double_number_line.dart';
import 'package:math_city/presentation/diagrams/fraction_bar.dart';
import 'package:math_city/presentation/diagrams/histogram.dart';
import 'package:math_city/presentation/diagrams/length_bars.dart';
import 'package:math_city/presentation/diagrams/line_figure.dart';
import 'package:math_city/presentation/diagrams/net_3d.dart';
import 'package:math_city/presentation/diagrams/number_line.dart';
import 'package:math_city/presentation/diagrams/percent_grid.dart';
import 'package:math_city/presentation/diagrams/picture_graph.dart';
import 'package:math_city/presentation/diagrams/polygon.dart';
import 'package:math_city/presentation/diagrams/positional_scene.dart';
import 'package:math_city/presentation/diagrams/protractor.dart';
import 'package:math_city/presentation/diagrams/ruler.dart';
import 'package:math_city/presentation/diagrams/scale_scene.dart';
import 'package:math_city/presentation/diagrams/scatter_plot.dart';
import 'package:math_city/presentation/diagrams/shape.dart';
import 'package:math_city/presentation/diagrams/sketch.dart';
import 'package:math_city/presentation/diagrams/spinner.dart';
import 'package:math_city/presentation/diagrams/tape_diagram.dart';
import 'package:math_city/presentation/diagrams/tree_diagram.dart';
import 'package:math_city/presentation/diagrams/triangle_angles.dart';
import 'package:math_city/presentation/diagrams/two_way_table.dart';
import 'package:math_city/presentation/diagrams/work_board.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';
import 'package:math_city/presentation/widgets/speech.dart';

/// Whether [spec]'s widget draws dotted, tappable [SpokenLabel]s — the
/// diagrams whose words are Flutter text. The chart-style diagrams paint
/// their labels on a canvas and can't be tapped yet.
bool hasSpokenLabels(DiagramSpec spec) => switch (spec) {
  LengthBarsSpec() ||
  PictureGraphSpec() ||
  TapeDiagramSpec() ||
  TwoWayTableSpec() ||
  PositionalSceneSpec() => true,
  _ => false,
};

/// Dispatches a [DiagramSpec] (pure-Dart value type) to the corresponding
/// Flutter widget. Used by the question screen so generators in
/// `lib/domain/questions/` never import Flutter.
class DiagramRenderer extends StatelessWidget {
  const DiagramRenderer({
    required this.spec,
    this.stepInput,
    this.room,
    super.key,
  });

  final DiagramSpec spec;

  /// During a walk-through step: what has been typed into the diagram's
  /// entry boxes, and the wrong answers given. Most diagrams ignore it.
  final DiagramStepInput? stepInput;

  /// The space the diagram may fill. The pictures that can use more of it
  /// grow into it; without it every picture has its plain size.
  final Size? room;

  @override
  Widget build(BuildContext context) => switch (spec) {
    final FractionBarSpec s => FractionBar(spec: s),
    final NumberLineSpec s => NumberLine(spec: s),
    final ClockSpec s => Clock(spec: s),
    final AreaGridSpec s => AreaGrid(
      spec: s,
      cellSize: AreaGrid.cellSizeFor(s, room),
    ),
    final PercentGridSpec s => PercentGrid(spec: s),
    final CoordinatePlaneSpec s => CoordinatePlane(spec: s, room: room),
    final BarChartSpec s => BarChart(spec: s, room: room),
    final DotPlotSpec s => DotPlot(spec: s),
    final HistogramSpec s => Histogram(spec: s),
    final BoxPlotSpec s => BoxPlot(spec: s),
    final TreeDiagramSpec s => TreeDiagram(spec: s),
    final TwoWayTableSpec s => TwoWayTable(spec: s),
    final AngleSpec s => Angle(spec: s),
    final TriangleAnglesSpec s => TriangleAngles(spec: s),
    final PictureGraphSpec s => PictureGraph(spec: s),
    final RulerSpec s => Ruler(spec: s),
    final ProtractorSpec s => Protractor(spec: s),
    final ShapeSpec s => Shape(spec: s),
    final PolygonSpec s => Polygon(spec: s),
    final ScatterPlotSpec s => ScatterPlot(spec: s, room: room),
    final ColumnArithmeticSpec s => ColumnArithmetic(
      spec: s,
      stepInput: stepInput,
    ),
    final BaseTenBlocksSpec s => BaseTenBlocks(spec: s),
    final TapeDiagramSpec s => TapeDiagram(spec: s),
    final WorkBoardSpec s => WorkBoard(spec: s, maxHeight: room?.height),
    final ScaleSceneSpec s => ScaleScene(
      spec: s,
      missed: stepInput?.missed ?? const [],
    ),
    final DoubleNumberLineSpec s => DoubleNumberLine(spec: s),
    final LineFigureSpec s => LineFigure(spec: s),
    final LengthBarsSpec s => LengthBars(spec: s),
    final PositionalSceneSpec s => PositionalScene(spec: s, room: room),
    final Box3DSpec s => Box3D(spec: s),
    final Net3DSpec s => Net3D(spec: s),
    final SketchSpec s => Sketch(spec: s),
    final CircleSpec s => Circle(spec: s),
    final SpinnerSpec s => Spinner(spec: s),
  };
}
