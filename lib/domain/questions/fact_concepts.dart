/// Concepts that are a fact to know, not a problem to work out (plan.md
/// Phase 15, *Recall and names*): number facts, times tables, counting
/// sequences, and the names and rules of shapes, angles and number kinds.
///
/// Two things follow from being on this list. A missed question **comes
/// back once** as the last question of the same block
/// (`QuestionBlock.repeatLater`), because a fact is learned by meeting it
/// again; and the concept's walk-through, where it has one, is a picture
/// or the defining feature (one or two steps), not a chain of sums.
///
/// IDs are permanent; an ID the catalog no longer knows is simply never
/// asked for.
library;

/// Facts recalled: the answer is known or it isn't.
const Set<String> recallConcepts = {
  'count_to_10',
  'count_to_20',
  'count_to_100_by_1',
  'count_to_100_by_10',
  'count_to_120',
  'count_forward_from_n',
  'one_more_one_less_within_20',
  'ten_more_ten_less',
  'skip_count_2',
  'skip_count_5',
  'skip_count_10',
  'skip_count_100',
  'count_within_1000',
  'powers_of_10',
  'sqrt_perfect_squares',
  'cbrt_perfect_cubes',
  'add_within_5',
  'sub_within_5',
  'add_within_10',
  'sub_within_10',
  'make_10_pair',
  'decompose_10',
  'add_within_20',
  'sub_within_20',
  'add_2digit_1digit',
  'add_2digit_multiple_of_10',
  'sub_multiples_of_10',
  'add_within_100',
  'sub_within_100',
  'mental_add_10_or_100',
  'add_sub_fluency_within_20',
  'mult_facts_within_100',
  'mult_facts_2',
  'mult_facts_5',
  'mult_facts_10',
  'mult_facts_3',
  'mult_facts_4',
  'mult_facts_6',
  'mult_facts_7',
  'mult_facts_8',
  'mult_facts_9',
  'div_facts_within_100',
};

/// Names and rules: a word or a class to recognize.
const Set<String> nameConcepts = {
  'read_numerals_0_20',
  'write_numerals_0_20',
  'compare_numerals_1_10',
  'even_odd',
  'prime_or_composite',
  'equal_sign_meaning',
  'commutative_add',
  'associative_add',
  'commutative_mult',
  'associative_mult',
  'mult_as_scaling',
  'repeating_decimal_recognize',
  'ratio_language',
  'describe_attribute',
  'estimate_length',
  'am_pm',
  'identify_shape_2d',
  'identify_shape_3d',
  'positional_words',
  'shape_attributes_basic',
  'compose_shapes',
  'partition_circle_rect_halves',
  'identify_polygons',
  'classify_quadrilaterals',
  'identify_lines_rays_segments',
  'right_acute_obtuse_angle',
  'parallel_perpendicular_lines',
  'classify_2d_by_lines_angles',
  'line_of_symmetry',
  'classify_2d_hierarchy',
  'triangle_inequality_recognize',
  'cross_section_3d',
  'congruence_via_transformations',
  'similarity_via_transformations',
  'irrational_recognize',
  'write_expression_from_words',
  'identify_parts_expression',
  'dependent_independent_vars',
  'solve_linear_eq_no_or_inf',
  'identify_linear_vs_nonlinear',
  'function_definition_check',
  'qualitative_graph_features',
  'inspect_system_no_solution',
  'classify_count_categories',
  'statistical_question',
  'describe_distribution',
  'sampling_representativeness',
  'probability_zero_to_one',
  'scatter_plot_describe',
};

/// Whether a missed question of [conceptId] returns later in its block.
bool comesBackAfterMiss(String conceptId) =>
    recallConcepts.contains(conceptId) || nameConcepts.contains(conceptId);
