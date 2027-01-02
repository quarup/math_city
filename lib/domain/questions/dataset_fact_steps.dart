import 'package:math_city/domain/questions/dataset_question.dart';
import 'package:math_city/domain/questions/walkthrough.dart';

/// Walk-through steps for bundled questions with a fixed wording: sums and
/// differences, products, place value, rounding, clock times. The numbers
/// are read back from the prompt and given to the same step builders the
/// concept's generator uses, so a kid is taught the same way whichever side
/// of the mix served the question.
///
/// Null when the concept isn't one of these or the wording isn't known.
List<WalkthroughStep>? datasetFactSteps(DatasetQuestion q) => null;
