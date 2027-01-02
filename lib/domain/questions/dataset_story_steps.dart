import 'package:math_city/domain/questions/dataset_question.dart';
import 'package:math_city/domain/questions/walkthrough.dart';

/// Walk-through steps for bundled questions that carry their own working:
/// word problems, whose worked lines become the steps, and the four
/// concepts served only by the bundled data (`closest_to_target`,
/// `kth_value_in_list`, `sort_rationals`, `function_evaluate_at_point`).
///
/// Null when the concept isn't one of these or the working can't be turned
/// into steps that lead to the answer.
List<WalkthroughStep>? datasetStorySteps(DatasetQuestion q) => null;
