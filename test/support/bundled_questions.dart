import 'dart:convert';
import 'dart:io';

import 'package:math_city/domain/questions/dataset_question.dart';

/// Every bundled question, by concept, read straight from the asset files.
Map<String, List<DatasetQuestion>> loadBundledQuestions() {
  final out = <String, List<DatasetQuestion>>{};
  final files =
      Directory('assets/data/dataset_questions')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in files) {
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final item in json['items'] as List<dynamic>) {
      final q = DatasetQuestion.fromJson(item as Map<String, dynamic>);
      (out[q.conceptId] ??= []).add(q);
    }
  }
  return out;
}
