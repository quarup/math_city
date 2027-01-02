import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:math_city/domain/city/construction_site.dart';
import 'package:math_city/domain/concepts/concept_registry.dart';
import 'package:math_city/domain/economy/question_block.dart';
import 'package:math_city/domain/proficiency/proficiency_band.dart';
import 'package:math_city/domain/questions/answer_check.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/fact_concepts.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/scratch_pad.dart';
import 'package:math_city/domain/questions/spoken_text.dart';
import 'package:math_city/domain/questions/walkthrough_rules.dart';
import 'package:math_city/presentation/block/block_recap.dart';
import 'package:math_city/presentation/diagrams/diagram_renderer.dart';
import 'package:math_city/presentation/question/fraction_boxes.dart';
import 'package:math_city/presentation/question/number_pad_widget.dart';
import 'package:math_city/presentation/question/scratch_pad.dart';
import 'package:math_city/presentation/result/result_screen.dart';
import 'package:math_city/presentation/theme/app_palette.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';
import 'package:math_city/presentation/widgets/coin_icon.dart';
import 'package:math_city/presentation/widgets/keep_together.dart';
import 'package:math_city/presentation/widgets/on_side.dart';
import 'package:math_city/presentation/widgets/site_progress_bar.dart';
import 'package:math_city/presentation/widgets/speech.dart';
import 'package:math_city/presentation/widgets/speech_toggle_button.dart';
import 'package:math_city/services/debug_harness.dart';
import 'package:math_city/services/tts_service.dart';
import 'package:math_city/state/game_session_provider.dart';
import 'package:math_city/state/introduced_concepts_provider.dart';
import 'package:math_city/state/proficiency_provider.dart';
import 'package:math_city/state/tts_provider.dart';

/// One problem. In real play it's one slot of a [QuestionBlock]: a correct
/// answer bumps the AppBar's site bar (`paid / price` of the construction
/// site the coins pay into) and moves straight on to the next question (or
/// the block summary) — no green screen.
///
/// A wrong answer on a question that has steps does not leave this screen
/// (plan.md Phase 15): depending on the player's track record it gets one
/// more try, or a guided walk-through — small questions about the same
/// problem, answered on its diagram — and then the same question back
/// with no help. The rules are `afterMiss` and `effectsOf`; this screen
/// walks them. Only a question without steps, or a miss after the help,
/// goes to the red explanation screen, which then continues the block.
///
/// In debug mode (no block) it keeps the original single-question
/// semantics — answer → [ResultScreen] → pop — which is what the UX-sweep
/// harness drives; with a [debugTrack] it plays the walk-through rules
/// too, without saving anything.
class QuestionScreen extends ConsumerStatefulWidget {
  const QuestionScreen({
    required this.conceptId,
    required this.band,
    this.block,
    this.debugMode = false,
    this.seed,
    this.question,
    this.debugTrack,
    super.key,
  }) : assert(debugMode || block != null, 'real play always runs in a block'),
       assert(
         debugTrack == null || debugMode,
         'a debug track only makes sense in debug mode',
       );

  final String conceptId;

  /// The proficiency band at the time the wheel landed. In debug mode it
  /// alone picks the input mode (MC vs number pad, which sets the pay rate);
  /// in real play the block's [QuestionBlock.usesKeypad] gate decides.
  final ProficiencyBand band;

  /// The block this question belongs to (null in debug mode).
  final QuestionBlock? block;

  /// When true (kDebugMode-only entry from `ConceptDebugScreen` and the
  /// UX-sweep harness): proficiency tracking is skipped, no coins are paid,
  /// and the result screen pops back to the picker instead of continuing a
  /// block. Player profile state stays untouched.
  final bool debugMode;

  /// When set, the question and its choice order are drawn from
  /// `Random(seed)` instead of an unseeded one, so the same seed replays
  /// the identical question. Used by the kDebugMode UX-sweep harness to
  /// show the same question twice — once answered right, once wrong.
  final int? seed;

  /// The question to show, already drawn by [drawNextQuestion] (every block
  /// question after the first). Null: the screen draws its own.
  final GeneratedQuestion? question;

  /// Debug mode only: play the walk-through rules as this kind of player
  /// would meet them, instead of going straight to the result screen.
  /// Null keeps the plain answer → result flow.
  final DebugTrack? debugTrack;

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

/// The player histories a debug question can pretend to have, matching the
/// three trigger rules (plan.md Phase 15 *When it triggers*).
enum DebugTrack {
  /// A brand new concept: the walk-through opens before any attempt.
  intro,

  /// Little track record in this input mode: a miss starts the
  /// walk-through at once.
  newInMode,

  /// Usually right: a miss gets one more try, the second miss the
  /// walk-through.
  steady,
}

/// The block's next question — one it hasn't asked yet — or null after
/// shortening the block, when the concept has run out of new questions.
/// Only called mid-block, so the question source has already loaded.
GeneratedQuestion? drawNextQuestion(WidgetRef ref, QuestionBlock block) {
  final source = ref.read(questionSourceProvider).requireValue;
  // A missed fact comes back as the block's last question.
  final again = block.takeRepeat();
  if (again != null) return again;
  final q = block.drawUnique(() => source.generate(block.conceptId));
  if (q == null) block.endEarly();
  return q;
}

class _QuestionScreenState extends ConsumerState<QuestionScreen>
    with SingleTickerProviderStateMixin {
  GeneratedQuestion? _question;
  List<String> _shuffledChoices = const [];
  bool _useNumberPad = false;

  /// An answer is being handled (saved, celebrated, navigated away from):
  /// taps are ignored until the problem moves on.
  bool _busy = false;

  /// Where this problem stands (plan.md Phase 15).
  ProblemPhase _phase = ProblemPhase.attempt;

  /// The walk-through came before any attempt (a brand new concept).
  bool _openedWithWalkthrough = false;

  /// A first miss has been saved and the problem is still open. Leaving
  /// now resets the streak ([ProblemOutcome.abandoned]), so walking away
  /// from the help is not the cheap way out.
  bool _missOpen = false;

  /// The step on screen during the walk-through.
  int _stepIndex = 0;

  /// The step on screen was missed: its answer shows as a ghost to copy.
  bool _ghost = false;

  /// What has been typed for the step on screen.
  String _typed = '';

  /// Each step's choices in display order, shuffled once.
  List<List<String>> _stepChoices = const [];

  /// The two-box fraction: what the walk-through has filled so far, or
  /// what the player has typed on the question itself.
  String _fracNum = '';
  String _fracDen = '';
  FractionSlot _fracActive = FractionSlot.numerator;

  /// On the second try: the choice already tried, now struck out.
  String? _struck;

  /// Wrong answers to this question so far, for a walk-through picture
  /// that can draw one.
  final List<String> _missed = [];

  /// Cached in `initState` for `dispose` (see [_tts]).
  late final ProficiencyNotifier _proficiency;

  /// The scratch pad, for concepts whose questions are minutes of written
  /// work (`usesScratchPad`): squared paper between the question and the
  /// answer, the keypad folded into an Answer button that slides it up.
  late final bool _usesPad = usesScratchPad(widget.conceptId);
  final ScratchPadController _pad = ScratchPadController();
  bool _sheetOpen = false;

  /// How far the paper has slid to keep the last ink clear of the open
  /// keypad (see [scratchSlideDistance]).
  Offset _paperShift = Offset.zero;
  final GlobalKey _padBodyKey = GlobalKey();
  final GlobalKey _paperKey = GlobalKey();
  final GlobalKey _sheetKey = GlobalKey();

  /// Cached in `initState`: `ref` is unsafe once the widget has been
  /// deactivated, so `dispose` cannot look the service up itself.
  late final TtsService _tts;

  /// While a payout is being celebrated the site bar shows this paid-in
  /// total instead of the live one (which the notifier has already
  /// persisted), so a bonus only lands after its card. Stays set once the
  /// site opens (its row is gone, so there is no live value to fall back on).
  int? _frozenPaid;

  /// The site as of this question's payment — keeps the bar's price and
  /// final state on screen after the site opened mid-block.
  ConstructionSite? _siteSnapshot;

  /// 1-based position of this question in its block, fixed at build time so
  /// the header doesn't tick over during the counter beat.
  late final int _questionNumber = widget.block?.currentIndex ?? 1;

  /// Counter reaction when the balance changes: a quick grow-and-settle
  /// plus a bright flash that fades over the same beat.
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseFlash;

  /// How long a correct answer lingers on screen for the counter reaction.
  static const Duration _counterBeat = Duration(milliseconds: 600);
  final List<OverlayEntry> _liveOverlays = <OverlayEntry>[];

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsServiceProvider);
    _proficiency = ref.read(proficiencyProvider.notifier);
    _pulseCtrl = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.5), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.5, end: 1), weight: 65),
    ]).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut));
    _pulseFlash = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 0.75), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 0), weight: 80),
    ]).animate(_pulseCtrl);
    unawaited(_loadQuestion());
  }

  Future<void> _loadQuestion() async {
    final source = await ref.read(questionSourceProvider.future);
    if (!mounted) return;
    // One Random drives both the generator and the choice shuffle, so a
    // given seed reproduces the screen exactly.
    final seed = widget.seed;
    final rand = seed == null ? null : Random(seed);
    GeneratedQuestion generate() =>
        source.generate(widget.conceptId, random: rand);
    // A block's first question can't repeat, so drawUnique always finds one.
    final q =
        widget.question ?? widget.block?.drawUnique(generate) ?? generate();
    final steps = q.steps;
    final opening =
        widget.debugTrack == DebugTrack.intro && steps != null ||
        (widget.block?.takeOpeningWalkthrough(hasSteps: steps != null) ??
            false);
    setState(() {
      _question = q;
      _shuffledChoices = List.of(q.allChoices)..shuffle(rand);
      _useNumberPad = _keypadEligible(q);
      _stepChoices = [
        for (final s in steps ?? const <WalkthroughStep>[])
          List.of(s.allChoices)..shuffle(rand),
      ];
      if (opening) {
        _openedWithWalkthrough = true;
        _phase = ProblemPhase.walkthrough;
      }
    });
    DebugHarness.instance.attachQuestion(
      question: q,
      displayedChoices: _shuffledChoices,
      usesKeypad: _useNumberPad,
      submit: (answer) => unawaited(_onAnswerSubmitted(answer)),
      submitStep: _submitStep,
      walkthroughState: _harnessState,
    );
    if (opening) {
      _speakStep();
      return;
    }
    // Read the prompt if it has a word in it; a bare sum ("31 − 14 = ?")
    // waits for a tap on its speaker. For the youngest players the answers
    // follow when they are words too, since a child who can't read "above"
    // can't pick it either.
    if (hasReadableWords(q.prompt)) {
      unawaited(
        speakAllIfEnabled(ref, [
          _promptItem(q),
          if (_readsChoicesAloud(q)) ..._choiceItems(),
        ], owner: this),
      );
    }
    if (q.diagram != null && hasSpokenLabels(q.diagram!)) {
      if (SpokenLabel.hintsLeft > 0) SpokenLabel.hintsLeft--;
    }
  }

  static SpeechItem _promptItem(GeneratedQuestion q) =>
      SpeechItem('prompt', q.prompt);

  List<SpeechItem> _choiceItems() => [
    for (var i = 0; i < _shuffledChoices.length; i++)
      SpeechItem('choice:$i', _shuffledChoices[i]),
  ];

  bool _readsChoicesAloud(GeneratedQuestion q) =>
      !_useNumberPad &&
      (findConceptById(widget.conceptId)?.primaryGrade ?? 9) <= 2 &&
      _shuffledChoices.any(hasReadableWords);

  @override
  void dispose() {
    // Silence anything still in flight when the player leaves the screen.
    // After this frame: stopping tells the speaker buttons, and they can't
    // rebuild while this screen is being taken down.
    unawaited(Future.microtask(() => _tts.stop(owner: this)));
    if (_missOpen && !widget.debugMode) {
      unawaited(
        _proficiency.recordAnswer(
          widget.conceptId,
          correct: false,
          usesKeypad: _useNumberPad,
          outcome: ProblemOutcome.abandoned,
        ),
      );
    }
    for (final e in _liveOverlays) {
      e.remove();
    }
    _pulseCtrl.dispose();
    _pad.dispose();
    super.dispose();
  }

  /// The ink to hand the red screen: what the player wrote, or nothing.
  ScratchInk? get _inkForResult {
    if (!_usesPad) return null;
    final ink = _pad.ink;
    return ink.isEmpty ? null : ink;
  }

  /// Keypad eligibility is gated by band (plus, in real play, the block's
  /// MC-proficiency gate — see [keypadUnlocked]), answer format, AND the
  /// question's own opt-out. The keypad can only enter numeric values
  /// (digits + a small extra-chars row); answer formats whose surface form
  /// is text-shaped (string, commaList) force MC even at the comfortable
  /// band. Questions
  /// that read against a list of choices ("Which of these is a factor of
  /// 24?") set `multipleChoiceOnly` — their answer is numeric, but more than
  /// one number is right and only the stored one is accepted.
  bool _keypadEligible(GeneratedQuestion q) =>
      widget.band == ProficiencyBand.comfortable &&
      (widget.block?.usesKeypad ?? true) &&
      !q.multipleChoiceOnly &&
      formatSupportsKeypad(q.answerFormat);

  Future<void> _onAnswerSubmitted(String answer) async {
    if (_busy || _phase == ProblemPhase.walkthrough) return;
    final question = _question;
    if (question == null) return;
    _busy = true;

    final outcome = checkAnswer(question, answer);
    final isCorrect = outcome != AnswerOutcome.wrong;
    if (isCorrect) return _closeProblem(answer, outcome);

    // A fact that was missed is met again before the block ends.
    if (_phase == ProblemPhase.attempt &&
        comesBackAfterMiss(widget.conceptId)) {
      widget.block?.repeatLater(question);
    }

    _missed.add(answer);

    // A miss. Debug mode without a track keeps the single-question flow the
    // harness expects (straight to the red screen).
    final debug = widget.debugMode;
    final hasSteps =
        question.steps != null && (!debug || widget.debugTrack != null);
    var firstTryCorrect = 0;
    if (hasSteps && _phase == ProblemPhase.attempt) {
      firstTryCorrect = debug
          ? (widget.debugTrack == DebugTrack.steady
                ? kEstablishedFirstTryCorrect
                : 0)
          : await _proficiency.firstTryCorrectCount(
              widget.conceptId,
              usesKeypad: _useNumberPad,
            );
      if (!mounted) return;
    }
    final response = afterMiss(
      phase: _phase,
      hasSteps: hasSteps,
      firstTryCorrectInMode: firstTryCorrect,
    );
    if (response == MissResponse.showAnswer) {
      return _closeProblem(answer, outcome);
    }

    // The first miss is the measurement: save it now, while the problem
    // stays open for the second try or the walk-through.
    if (_phase == ProblemPhase.attempt && !debug) {
      _missOpen = true;
      await _proficiency.recordAnswer(
        widget.conceptId,
        correct: false,
        usesKeypad: _useNumberPad,
        outcome: ProblemOutcome.missOpened,
      );
      if (!mounted) return;
    }
    if (response == MissResponse.retry) {
      setState(() {
        _phase = ProblemPhase.retry;
        _struck = answer;
        _clearEntry();
        _busy = false;
      });
      return;
    }
    setState(() {
      _phase = ProblemPhase.walkthrough;
      _stepIndex = 0;
      _struck = null;
      _clearEntry();
      _busy = false;
    });
    _speakStep();
  }

  /// The answer that ends the problem: saves what it earned and moves on —
  /// to the next question, the block summary, or (on a miss) the red
  /// screen with the answer and its worked steps.
  Future<void> _closeProblem(String answer, AnswerOutcome outcome) async {
    final question = _question!;
    final isCorrect = outcome != AnswerOutcome.wrong;
    final problemOutcome = closingOutcome(
      phase: _phase,
      correct: isCorrect,
      openedWithWalkthrough: _openedWithWalkthrough,
    );
    _missOpen = false;

    // Debug mode: skip every persisted side-effect (proficiency, drip-feed,
    // coins) so testing a generator doesn't pollute player state.
    if (widget.debugMode) {
      unawaited(
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ResultScreen(
              question: question,
              selectedAnswer: answer,
              outcome: outcome,
              debugMode: true,
              ink: _inkForResult,
            ),
          ),
        ),
      );
      return;
    }

    final block = widget.block!;
    // Hold the site bar at the pre-answer total until the coins land.
    final siteBefore = ref.read(activeSiteProvider).value?.site;
    setState(() => _frozenPaid = siteBefore?.paidCoins);

    final reward = await _proficiency.recordAnswer(
      widget.conceptId,
      correct: isCorrect,
      usesKeypad: _useNumberPad,
      outcome: problemOutcome,
    );
    if (!mounted) return;
    block.record(reward);

    if (!isCorrect) {
      // The red screen is the teaching moment of last resort: it stays,
      // and it counts as one of the block's questions.
      unawaited(
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ResultScreen(
              question: question,
              selectedAnswer: answer,
              outcome: outcome,
              block: block,
              ink: _inkForResult,
            ),
          ),
        ),
      );
      return;
    }

    await _celebrate(reward, outcome, answer);
    if (!mounted) return;
    final next = block.isOver ? null : drawNextQuestion(ref, block);
    if (next == null) {
      finishBlock(context, ref, block);
      return;
    }
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => QuestionScreen(
            conceptId: widget.conceptId,
            band: widget.band,
            block: block,
            question: next,
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Walk-through
  // -------------------------------------------------------------------------

  void _clearEntry() {
    _typed = '';
    _ghost = false;
    _fracNum = '';
    _fracDen = '';
    _fracActive = FractionSlot.numerator;
  }

  WalkthroughStep? get _step {
    final steps = _question?.steps;
    if (_phase != ProblemPhase.walkthrough || steps == null) return null;
    return steps[_stepIndex];
  }

  StepEntry? get _stepEntry =>
      _step?.resolvedEntry(questionUsesKeypad: _useNumberPad);

  void _speakStep() {
    final step = _step;
    if (step == null || !hasReadableWords(step.prompt)) return;
    unawaited(
      speakAllIfEnabled(ref, [SpeechItem('prompt', step.prompt)], owner: this),
    );
  }

  /// An answer to the step on screen. Right: straight on to the next step
  /// (or back to the question, unassisted), with no pause — the dot and
  /// what was written turning green is the only signal. Wrong: the answer
  /// appears as a ghost to copy, and the miss counts against the earlier
  /// concept the step practices.
  void _submitStep(String input) {
    final step = _step;
    if (step == null || _busy) return;
    if (!step.accepts(input)) {
      final practices = step.practices;
      if (!_ghost && practices != null && !widget.debugMode) {
        unawaited(_proficiency.recordStepMiss(practices));
      }
      setState(() {
        _missed.add(input);
        _ghost = true;
        _typed = '';
      });
      return;
    }
    final last = _stepIndex == _question!.steps!.length - 1;
    setState(() {
      if (step.slot == FractionSlot.numerator) _fracNum = step.answer;
      if (step.slot == FractionSlot.denominator) _fracDen = step.answer;
      _ghost = false;
      _typed = '';
      if (last) {
        _phase = ProblemPhase.redo;
        _clearEntry();
      } else {
        _stepIndex++;
      }
    });
    if (last) {
      final q = _question!;
      if (hasReadableWords(q.prompt)) {
        unawaited(speakAllIfEnabled(ref, [_promptItem(q)], owner: this));
      }
    } else {
      _speakStep();
    }
  }

  /// A key of the keys-only pad during a typed step.
  void _onStepKey(String key) {
    final step = _step;
    if (step == null) return;
    final inPlace = step.entry == StepEntry.inPlace;
    // Cells take exactly their digits; a box or the pad a short number.
    final max = inPlace && step.slot == null ? step.answer.length : 8;
    if (key == NumberPadWidget.submitKey) {
      final complete = inPlace && step.slot == null
          ? _typed.length == max
          : _typed.isNotEmpty;
      if (complete) _submitStep(_typed);
      return;
    }
    setState(() {
      if (key == NumberPadWidget.backKey) {
        if (_typed.isNotEmpty) _typed = _typed.substring(0, _typed.length - 1);
      } else {
        // Cells on a sum take their digits as typed, zeros included.
        final next = inPlace && step.slot == null
            ? _typed + key
            : appendNumberKey(_typed, key);
        if (next.length <= max) _typed = next;
      }
    });
    // Copying the ghost finishes the step without reaching for Check.
    if (_ghost && _typed == step.answer) _submitStep(_typed);
  }

  /// A key of the keys-only pad on a question answered in the two-box
  /// fraction. Check moves to the empty box first, then submits `a/b`.
  void _onFractionKey(String key) {
    if (_busy) return;
    final top = _fracActive == FractionSlot.numerator;
    final current = top ? _fracNum : _fracDen;
    if (key == NumberPadWidget.submitKey) {
      if (_fracNum.isNotEmpty && _fracDen.isNotEmpty) {
        unawaited(_onAnswerSubmitted('$_fracNum/$_fracDen'));
      } else if (current.isNotEmpty) {
        setState(
          () => _fracActive = top
              ? FractionSlot.denominator
              : FractionSlot.numerator,
        );
      }
      return;
    }
    final typed = appendNumberKey(current, key);
    final next = key == NumberPadWidget.backKey
        ? (current.isEmpty ? '' : current.substring(0, current.length - 1))
        : (typed.length <= 3 ? typed : current);
    setState(() => top ? _fracNum = next : _fracDen = next);
  }

  /// Live walk-through state for the debug harness.
  Map<String, Object?> _harnessState() => <String, Object?>{
    'phase': _phase.name,
    'stepIndex': _phase == ProblemPhase.walkthrough ? _stepIndex : null,
    'stepCount': _question?.steps?.length ?? 0,
    'ghost': _ghost,
    'stepEntry': _stepEntry?.name,
    'stepChoices': _phase == ProblemPhase.walkthrough && _stepChoices.isNotEmpty
        ? _stepChoices[_stepIndex]
        : null,
    'struck': _struck,
  };

  /// Correct-answer feedback, in place of the old green screen: the AppBar
  /// site bar flashes and pulses as it fills by the answer's coins (the only
  /// payout animation — nothing appears over the answer), a nudge shows if
  /// the answer was equivalent but not canonical, and a band crossing gets
  /// its own bigger card followed by a second bump for the bonus.
  Future<void> _celebrate(
    AnswerReward reward,
    AnswerOutcome outcome,
    String answer,
  ) async {
    final payIn = reward.sitePayIn;
    if (payIn != null) _siteSnapshot = payIn.site;
    final after = payIn?.site.paidCoins;
    // Reveal the answer pay (but hold back any bonus until its card): the
    // bar stops at the price, so the answer's share is whatever fits.
    final mid = payIn == null || reward.bandBonuses.isEmpty
        ? after
        : min(after!, after - payIn.accepted + reward.coins);
    await _bumpCounter(mid);
    if (!mounted) return;

    if (outcome == AnswerOutcome.equivalentNonCanonical) {
      await _showCard(
        EquivalentNudgeCard(
          playerAnswer: answer,
          canonical: _question!.correctAnswer,
        ),
        const Duration(milliseconds: 1800),
      );
      if (!mounted) return;
    }

    for (final bonus in reward.bandBonuses) {
      await _showCard(
        _BandBonusBurst(bonus: bonus),
        const Duration(milliseconds: 1600),
      );
      if (!mounted) return;
      await _bumpCounter(after);
      if (!mounted) return;
    }
    // Keep the full bar on screen once the site opened; otherwise go live.
    final opened = payIn?.site.isFull ?? false;
    if (!opened && _frozenPaid != null) setState(() => _frozenPaid = null);
  }

  /// Shows [frozenAfter] on the site bar (null = the live total) with its
  /// flash-and-pulse, and holds one beat so the reaction is seen before the
  /// screen moves on.
  Future<void> _bumpCounter(int? frozenAfter) async {
    setState(() => _frozenPaid = frozenAfter);
    unawaited(_pulseCtrl.forward(from: 0));
    await Future<void>.delayed(_counterBeat);
  }

  Future<void> _showCard(Widget card, Duration hold) async {
    final entry = OverlayEntry(builder: (_) => _CenteredCard(child: card));
    await _hold(entry, hold);
  }

  Future<void> _hold(OverlayEntry entry, Duration duration) async {
    Overlay.of(context).insert(entry);
    _liveOverlays.add(entry);
    await Future<void>.delayed(duration);
    if (_liveOverlays.remove(entry)) entry.remove();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final question = _question;
    final block = widget.block;

    // The bar is one slim row: nobody reads a concept title, and its
    // height is better spent on the diagram (user, 2027-01-01). It holds
    // where the problem stands (second try, the walk-through and its
    // dots, "now you try"), or else just the block's count.
    final banner = question == null ? null : _phaseBanner(question);
    final count = block == null || block.size == 1
        ? null
        : Text(
            '$_questionNumber of ${block.size}',
            style: theme.textTheme.titleMedium,
          );
    final title = banner ?? count;

    // The site the coins pay into: live while it is open, else the last
    // payment's snapshot (the row is gone once it opened).
    final site = ref.watch(activeSiteProvider).value?.site ?? _siteSnapshot;
    // The toggle only governs reading a screen on its own; the speakers on
    // the prompt and the answers work either way.
    final actions = <Widget>[
      const SpeechToggleIconButton(),
      if (block != null) ...[
        if (site != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AnimatedBuilder(
              animation: _pulseCtrl,
              // A warm-white wash over icon and digits, strongest right as
              // the number changes, gone by the end of the pulse.
              builder: (_, child) => ColorFiltered(
                colorFilter: ColorFilter.mode(
                  const Color(0xFFFFF3B0).withValues(alpha: _pulseFlash.value),
                  BlendMode.srcATop,
                ),
                child: ScaleTransition(scale: _pulseScale, child: child),
              ),
              child: SiteProgressBar(
                paid: _frozenPaid ?? site.paidCoins,
                price: site.price,
                compact: true,
              ),
            ),
          ),
      ],
    ];

    // Stop answering: pop the chain, which lands back on the wheel over
    // the site (answers already given stay paid in). Debug questions were
    // pushed from the concept list, so back just returns there.
    final leading = IconButton(
      icon: const Icon(Icons.close_rounded),
      tooltip: 'Stop',
      onPressed: () => Navigator.of(context).pop(),
    );

    if (question == null) {
      return Scaffold(
        appBar: AppBar(
          title: title,
          leading: leading,
          actions: actions,
          toolbarHeight: kSideToolbarHeight,
        ),
        body: const SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }

    final step = _step;
    final diagram = step == null
        ? question.diagram
        : step.diagram ?? question.diagram;
    final showDottedHint =
        diagram != null &&
        hasSpokenLabels(diagram) &&
        SpokenLabel.hintsLeft > 0;
    final pane = _promptPane(
      step?.prompt ?? question.prompt,
      diagram,
      showDottedHint,
    );
    final promptPane = pane;
    return LayoutBuilder(
      builder: (context, c) {
        final side = isOnSide(c);
        return Scaffold(
          appBar: AppBar(
            title: title,
            titleSpacing: 0,
            leading: leading,
            actions: actions,
            toolbarHeight: kSideToolbarHeight,
          ),
          body: SpeechScope(
            service: _tts,
            owner: this,
            child: SafeArea(
              // The paper is for working the whole question out; a step
              // is answered on the step's own diagram.
              child: _usesPad && step == null
                  ? _padBody(
                      question,
                      side: side,
                      constraints: c,
                    )
                  : side
                  ? _sideBody(question, promptPane)
                  : _uprightBody(question, promptPane),
            ),
          ),
        );
      },
    );
  }

  /// Upright: the prompt (and diagram) above, the answers below.
  Widget _uprightBody(GeneratedQuestion question, Widget promptPane) => Padding(
    padding: const EdgeInsets.all(24),
    child: LayoutBuilder(
      builder: (context, box) {
        final field = _showsChoices ? null : _entryField(question);
        // A step's field sits between the prompt and the keys, which a
        // short phone has no room for at full key height: the keys give
        // up some of theirs.
        final shortScreen = field != null && box.maxHeight < 600;
        // On a phone a picture shares the height with the answers: those
        // are drawn lower then, so that the picture stays readable.
        final pictureOnPhone =
            (_step?.diagram ?? question.diagram) != null && box.maxHeight < 720;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: promptPane),
            const SizedBox(height: 16),
            if (_showsChoices &&
                (_step != null ||
                    question.diagram != null ||
                    question.prompt.length > 120) &&
                _choicesFitGrid(box.maxWidth))
              // Beside a diagram or a long story, short answers go two by two
              // and leave it the height.
              _choiceGrid(question)
            else if (_showsChoices && pictureOnPhone)
              _choiceRows()
            else if (_showsChoices)
              for (var i = 0; i < _choices.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: _choiceButton(i),
                )
            else ...[
              if (field != null) ...[
                Center(child: field),
                const SizedBox(height: 12),
              ],
              if (shortScreen)
                SizedBox(
                  height: 208,
                  child: _numberPad(question, fill: true),
                )
              else if (pictureOnPhone && (field != null || _step != null))
                // Keys only, the symbols beside the digits.
                SizedBox(
                  height: 228,
                  child: _numberPad(question, fill: true),
                )
              else if (_step == null &&
                  field == null &&
                  (pictureOnPhone ||
                      (question.prompt.length > 120 && box.maxHeight < 600)))
                // A picture, or a long story on a short phone: smaller keys,
                // the symbols beside the digits (the pad's own answer field
                // is part of this height).
                SizedBox(
                  height: box.maxHeight < 600 ? 250 : 290,
                  child: _numberPad(question, fill: true),
                )
              else
                _numberPad(question, fill: false),
            ],
          ],
        );
      },
    ),
  );

  /// Whether the choices on screen all fit half the [width] on one line
  /// (numbers, coordinates, short words), and so can go in the 2 × 2 grid.
  /// Measured, not counted in letters: "trapezoid" needs far more room than
  /// "(−3, −12)".
  bool _choicesFitGrid(double width) {
    // Half the row, less the button's padding and the speaker beside it.
    final room = (width - 12) / 2 - 42 - (_choicesHaveWords ? 48 : 0);
    final style = Theme.of(context).textTheme.headlineSmall;
    return _choices.every((choice) {
      final text = TextPainter(
        text: TextSpan(text: choice, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final fits = text.width <= room;
      text.dispose();
      return fits;
    });
  }

  /// On a side: what to read on the left, what to tap on the right. The
  /// answers share the right pane's height — the choices up to their cap
  /// ([_sideChoices]) — and the keypad fills it outright.
  Widget _sideBody(GeneratedQuestion question, Widget promptPane) {
    final Widget answers;
    if (_showsChoices) {
      answers = _sideChoices();
    } else {
      final field = _entryField(question);
      final pad = _numberPad(question, fill: true);
      answers = field == null
          ? pad
          : Column(
              children: [
                field,
                const SizedBox(height: 8),
                Expanded(child: pad),
              ],
            );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      child: Row(
        children: [
          Expanded(flex: 11, child: promptPane),
          const SizedBox(width: 24),
          Expanded(flex: 8, child: answers),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Answers: choices, the number pad, or keys typed onto the working
  // -------------------------------------------------------------------------

  /// Whether what is on screen (the question, or the step) is answered by
  /// picking a choice.
  bool get _showsChoices {
    final entry = _stepEntry;
    return entry == null ? !_useNumberPad : entry == StepEntry.choices;
  }

  /// The choices on screen: the step's during the walk-through, else the
  /// question's.
  List<String> get _choices =>
      _step == null ? _shuffledChoices : _stepChoices[_stepIndex];

  bool get _choicesHaveWords => _choices.any(hasReadableWords);

  Widget _choiceButton(int i, {bool expand = false, bool slim = false}) {
    final label = _choices[i];
    final step = _step;
    final _ChoiceLook look;
    if (step != null && _ghost) {
      // A missed step: the right choice glows, the rest step back.
      look = label == step.answer ? _ChoiceLook.ghost : _ChoiceLook.off;
    } else if (step == null && label == _struck) {
      look = _ChoiceLook.off;
    } else {
      look = _ChoiceLook.normal;
    }
    return _ChoiceButton(
      label: label,
      itemId: 'choice:$i',
      speakerSlot: _choicesHaveWords,
      onTap: step == null
          ? () => _onAnswerSubmitted(label)
          : () => _submitStep(label),
      expand: expand,
      slim: slim,
      look: look,
    );
  }

  /// The pad for what is on screen. The question's own pad keeps its
  /// answer field; a step's pad (and the two-box fraction's) is keys only,
  /// since what is typed lands in [_entryField] or on the diagram.
  Widget _numberPad(GeneratedQuestion question, {required bool fill}) {
    final step = _step;
    if (step != null) {
      return NumberPadWidget.keys(
        onKey: _onStepKey,
        extraChars: step.entry == StepEntry.inPlace
            ? const []
            : stepKeypadCharsFor(step, question),
        fill: fill,
      );
    }
    if (question.usesFractionBoxes) {
      return NumberPadWidget.keys(onKey: _onFractionKey, fill: fill);
    }
    return NumberPadWidget(
      // A fresh, empty pad for the second try and for the redo.
      key: ValueKey('pad-${_phase.name}'),
      onSubmit: _onAnswerSubmitted,
      extraChars: _extraCharsFor(question),
      fill: fill,
    );
  }

  /// Where typed keys show, when that is not the pad's own answer field:
  /// the two-box fraction, or a step's answer box. Null when the pad shows
  /// its own field, or the keys land on the diagram.
  Widget? _entryField(GeneratedQuestion question) {
    final step = _step;
    if (step == null) {
      if (!question.usesFractionBoxes) return null;
      FractionBoxState state(FractionSlot slot) =>
          _fracActive == slot ? FractionBoxState.active : FractionBoxState.open;
      return FractionBoxes(
        numerator: _fracNum,
        denominator: _fracDen,
        numeratorState: state(FractionSlot.numerator),
        denominatorState: state(FractionSlot.denominator),
        onTap: (slot) => setState(() => _fracActive = slot),
      );
    }
    if (step.slot != null) {
      // One box is this step's; the other is locked, or already filled
      // (and green) by an earlier step.
      FractionBoxState state(FractionSlot slot, String filled) =>
          step.slot == slot
          ? FractionBoxState.active
          : filled.isEmpty
          ? FractionBoxState.locked
          : FractionBoxState.kept;
      final top = step.slot == FractionSlot.numerator;
      return FractionBoxes(
        numerator: top ? _typed : _fracNum,
        denominator: top ? _fracDen : _typed,
        numeratorState: state(FractionSlot.numerator, _fracNum),
        denominatorState: state(FractionSlot.denominator, _fracDen),
        ghostNumerator: top && _ghost ? step.answer : '',
        ghostDenominator: !top && _ghost ? step.answer : '',
      );
    }
    if (step.entry == StepEntry.inPlace) return null; // boxes on the diagram
    return _StepAnswerBox(typed: _typed, ghost: _ghost ? step.answer : '');
  }

  /// The strip above the prompt that says where the problem stands, with
  /// the walk-through's progress dots. Null on a plain first try.
  Widget? _phaseBanner(GeneratedQuestion question) {
    switch (_phase) {
      case ProblemPhase.attempt:
        return null;
      case ProblemPhase.retry:
        return const _PhaseBanner(
          text: 'Not quite. Have another look.',
          tone: _BannerTone.neutral,
        );
      case ProblemPhase.walkthrough:
        return _PhaseBanner(
          text: _ghost ? 'Try again' : "Let's work it out together",
          tone: _BannerTone.together,
          steps: question.steps!.length,
          current: _stepIndex,
        );
      case ProblemPhase.redo:
        return const _PhaseBanner(
          text: 'Now you try. All by yourself.',
          tone: _BannerTone.solo,
        );
    }
  }

  /// The choices on a side, with or without the paper: one column that
  /// shares the right pane's height — four buttons grow to fill it and
  /// shrink to fit it — up to [kMaxSideChoiceHeight] each and
  /// [kMaxSideChoiceWidth] across, where they hold that size and sit
  /// centred in the pane. A phone's 358 × 345 dp pane is under the width
  /// cap and a touch over the height cap, so its buttons are the upright
  /// layout's 68 dp; a tablet's 512 × 734 dp pane no longer stretches each
  /// one into a 174 dp pill around a 24 sp label (issue #137). The label
  /// keeps that 24 sp: the height cap is the upright button's own height
  /// (18 dp of padding around one 32 dp line), so there is nothing to
  /// scale up, unlike the keypad's digits.
  Widget _sideChoices() {
    final n = _choices.length;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: kMaxSideChoiceWidth,
          maxHeight: n * (kMaxSideChoiceHeight + 2 * _sideChoiceGap),
        ),
        child: Column(
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: _sideChoiceGap),
                  child: _choiceButton(i, expand: true),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Scratch pad layouts
  // -------------------------------------------------------------------------

  /// The question with its scratch pad. Upright: the prompt card, the
  /// paper, then the Answer button (keypad) or the choices in a 2 × 2 grid.
  /// On a side: the paper takes the left pane and the answers the right,
  /// as on every other question — except the keypad on a phone, where the
  /// paper is only ~290 dp tall and gets the full width instead, with the
  /// Answer button floating on it and the keypad sliding in from the right.
  /// A column figure (long + − × ÷) is printed on the paper itself and its
  /// one-word prompt is left out.
  Widget _padBody(
    GeneratedQuestion question, {
    required bool side,
    required BoxConstraints constraints,
  }) {
    final showCard = !isPaperFigure(question.diagram);
    final card = showCard
        ? _PromptCard(prompt: question.prompt, compact: true)
        : null;
    // An iPad on its side has room for the keypad beside the paper.
    final roomy = constraints.maxHeight >= 600;
    final floatingAnswer = side && _useNumberPad && !roomy;

    final paper = ScratchPaper(
      key: _paperKey,
      controller: _pad,
      figure: question.diagram,
      toolsOnLeft: floatingAnswer,
      corner: floatingAnswer ? _answerButton(compact: true) : null,
    );
    // Slides up (or left) while the keypad is open; clipped so the slid
    // part never paints over the card.
    final slidingPaper = ClipRect(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(
          _paperShift.dx,
          _paperShift.dy,
          0,
        ),
        child: paper,
      ),
    );
    final cardThenPaper = LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (card != null) ...[
            // A long prompt scrolls rather than squeezing the paper out
            // (with the banner above it there is 50 dp less to share).
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    box.maxHeight *
                    (question.prompt.length > 110 ? 0.62 : 0.45),
              ),
              child: card,
            ),
            const SizedBox(height: 12),
          ],
          Expanded(child: slidingPaper),
        ],
      ),
    );

    // Clipped: the slid-away keypad is translated at paint time, past the
    // Stack's bounds, and would otherwise show in the safe-area inset.
    if (!side) {
      return ClipRect(
        child: Stack(
          key: _padBodyKey,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cardThenPaper),
                  const SizedBox(height: 12),
                  if (_useNumberPad)
                    _answerButton()
                  else if (_choicesFitGrid(constraints.maxWidth - 40))
                    _choiceGrid(question)
                  else
                    _choiceRows(),
                ],
              ),
            ),
            if (_useNumberPad) _keypadSheet(question, side: false),
          ],
        ),
      );
    }

    if (floatingAnswer) {
      return ClipRect(
        child: Stack(
          key: _padBodyKey,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: cardThenPaper,
            ),
            _keypadSheet(question, side: true),
          ],
        ),
      );
    }

    final Widget answers;
    if (_useNumberPad) {
      answers = _numberPad(question, fill: true);
    } else {
      answers = _sideChoices();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      child: Row(
        children: [
          Expanded(flex: 11, child: cardThenPaper),
          const SizedBox(width: 24),
          Expanded(flex: 8, child: answers),
        ],
      ),
    );
  }

  /// Opens the keypad. One button in the keypad's own light green; the
  /// keypad itself only appears when asked, so the paper keeps the room.
  Widget _answerButton({bool compact = false}) {
    final theme = Theme.of(context);
    return FilledButton(
      onPressed: () => _openSheet(side: compact),
      style: FilledButton.styleFrom(
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        padding: EdgeInsets.symmetric(
          vertical: compact ? 12 : 15,
          horizontal: compact ? 26 : 20,
        ),
        textStyle: theme.textTheme.titleLarge,
        elevation: compact ? 2 : 0,
      ),
      child: const Text('Answer'),
    );
  }

  /// The choices under the paper, or under a picture on a phone, when one
  /// is too long for the grid ("Infinitely many"): one per row, in rows
  /// lower than the plain list's.
  Widget _choiceRows() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < _choices.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
          child: _choiceButton(i, slim: true),
        ),
    ],
  );

  /// Four choices in two rows of two: half the height of the stack, which
  /// is what buys the paper its room.
  Widget _choiceGrid(GeneratedQuestion question) {
    Widget choice(int i) => Expanded(child: _choiceButton(i, expand: true));
    // A step may offer two or three choices ("17 + 2" or "17 − 2").
    final n = _choices.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < n; r += 2)
          Padding(
            padding: EdgeInsets.only(top: r == 0 ? 0 : 10),
            child: SizedBox(
              height: 54,
              child: Row(
                children: [
                  choice(r),
                  const SizedBox(width: 10),
                  if (r + 1 < n) choice(r + 1) else const Spacer(),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// The keypad, slid in from the bottom (or the right on a phone on its
  /// side) over the paper, with a button to put it away again. Built even
  /// while closed so its size is known the moment Answer is tapped.
  Widget _keypadSheet(GeneratedQuestion question, {required bool side}) {
    final theme = Theme.of(context);
    final hide = IconButton(
      icon: Icon(
        side ? Icons.chevron_right_rounded : Icons.expand_more_rounded,
      ),
      tooltip: 'Hide keypad',
      onPressed: _closeSheet,
    );
    final sheet = Material(
      key: _sheetKey,
      color: theme.colorScheme.surface,
      elevation: 10,
      borderRadius: side
          ? const BorderRadius.horizontal(left: Radius.circular(18))
          : const BorderRadius.vertical(top: Radius.circular(18)),
      child: side
          ? Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                children: [
                  Align(alignment: Alignment.centerRight, child: hide),
                  Expanded(child: _numberPad(question, fill: true)),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(alignment: Alignment.centerRight, child: hide),
                  _numberPad(question, fill: false),
                ],
              ),
            ),
    );
    return Positioned(
      left: side ? null : 0,
      right: 0,
      top: side ? 0 : null,
      bottom: 0,
      width: side ? 320 : null,
      child: IgnorePointer(
        ignoring: !_sheetOpen,
        child: AnimatedSlide(
          offset: _sheetOpen
              ? Offset.zero
              : side
              ? const Offset(1.05, 0)
              : const Offset(0, 1.05),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: sheet,
        ),
      ),
    );
  }

  /// Slides the keypad in and the paper out of its way by the K2 rule:
  /// just far enough that the most recent stroke stays in view.
  void _openSheet({required bool side}) {
    var shift = Offset.zero;
    final body = _padBodyKey.currentContext?.findRenderObject() as RenderBox?;
    final paper = _paperKey.currentContext?.findRenderObject() as RenderBox?;
    final sheet = _sheetKey.currentContext?.findRenderObject() as RenderBox?;
    if (body != null && paper != null && sheet != null) {
      final origin = paper.localToGlobal(Offset.zero, ancestor: body);
      final ink = _pad.ink;
      if (side) {
        final covered =
            origin.dx + paper.size.width - (body.size.width - sheet.size.width);
        final d = scratchSlideDistance(
          lastInk: ink.lastInkRight,
          paperExtent: paper.size.width,
          covered: covered,
        );
        shift = Offset(-d, 0);
      } else {
        final covered =
            origin.dy +
            paper.size.height -
            (body.size.height - sheet.size.height);
        final d = scratchSlideDistance(
          lastInk: ink.lastInkBottom,
          paperExtent: paper.size.height,
          covered: covered,
        );
        shift = Offset(0, -d);
      }
    }
    setState(() {
      _sheetOpen = true;
      _paperShift = shift;
    });
  }

  void _closeSheet() => setState(() {
    _sheetOpen = false;
    _paperShift = Offset.zero;
  });

  /// The prompt card, with the diagram above it when there is one.
  ///
  /// With a diagram: the diagram is measured FIRST at its natural size
  /// (capped at 45% of the space, so a long prompt can never crush it into
  /// a speck), and the prompt card gets the true remainder — a short
  /// diagram (ruler, number line) hands its unused space to the card
  /// instead of reserving a fixed slot that left the card clipped
  /// mid-glyph while empty space sat above it. The card scrolls only when
  /// the prompt genuinely exceeds what's left.
  ///
  /// Without one, the card has the whole pane. Either way it steps its type
  /// down until the prompt fits, and scrolls when none does ([_PromptCard]).
  Widget _promptPane(String prompt, DiagramSpec? diagram, bool showDottedHint) {
    if (diagram == null) {
      return Center(
        child: _PromptCard(prompt: prompt, step: _step != null),
      );
    }
    final step = _step;
    return CustomMultiChildLayout(
      delegate: _DiagramThenCardLayout(),
      children: [
        LayoutId(
          id: _QuestionSlot.diagram,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: LayoutBuilder(
              builder: (context, constraints) => FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  // Bound the width so self-sizing diagram widgets lay out
                  // at phone width; FittedBox then scales the result down
                  // if the height binds.
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DiagramRenderer(
                        spec: diagram,
                        room: constraints.biggest,
                        stepInput: step == null
                            ? null
                            : step.entry == StepEntry.inPlace
                            ? DiagramStepInput(
                                typed: _typed,
                                ghost: _ghost ? step.answer : '',
                              )
                            : DiagramStepInput(missed: _missed),
                      ),
                      if (showDottedHint)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: DottedWordHint(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        LayoutId(
          id: _QuestionSlot.card,
          child: _PromptCard(
            prompt: prompt,
            compact: true,
            overKeypad: !_showsChoices,
            step: step != null,
          ),
        ),
      ],
    );
  }
}

/// The largest a choice button gets in a side layout, so a tablet's pane
/// holds a column of pills like a phone's rather than four rings with a
/// label lost in each. The height is one button; the width is the whole
/// stack, speaker slot included, before the [_sideChoiceGap] above and
/// below each button.
const double kMaxSideChoiceHeight = 68;
const double kMaxSideChoiceWidth = 480;

const double _sideChoiceGap = 5;

/// Whether the on-screen number pad can produce a valid answer for this
/// format. `string` and `commaList` are text-shaped (English words,
/// comma-separated mixed-form lists) and don't fit the pad's digit + few
/// extra-chars model — those force MC even at the comfortable band.
///
/// Exposed (rather than file-private) so the keypad/MC gate has a
/// unit-test contract that doesn't require pumping a widget.
bool formatSupportsKeypad(AnswerFormat fmt) {
  switch (fmt) {
    case AnswerFormat.integer:
    case AnswerFormat.fraction:
    case AnswerFormat.mixedNumber:
    case AnswerFormat.decimal:
      return true;
    case AnswerFormat.string:
    case AnswerFormat.commaList:
      return false;
  }
}

/// Symbol keys the pad shows above the digits, derived from the union of
/// ALL four choices — never from the correct answer alone, which leaked
/// it: a − key appeared iff the answer was negative (fatal in a concept
/// about sign rules) and the / key vanished iff a fraction sum happened
/// to simplify to a whole number.
///
/// Distractors are crafted to cover the plausible answer shapes (sign
/// flips, un-reduced fractions), so their union is exactly "what this
/// question type may need" without saying which shape is right. Only
/// known pad symbols are surfaced (dataset distractors can carry commas
/// and other untypeable notation), and the ASCII hyphen is folded into
/// the typeset − the parsers accept.
///
/// Exposed for unit tests.
List<String> extraKeypadCharsFor(GeneratedQuestion q) {
  const order = ['−', '+', '.', '/', ' ', ':', 'R'];
  final present = <String>{};
  for (final choice in q.allChoices) {
    for (final raw in choice.split('')) {
      final c = raw == '-' ? '−' : raw;
      if (order.contains(c)) present.add(c);
    }
  }
  return [
    for (final c in order)
      if (present.contains(c)) c,
  ];
}

List<String> _extraCharsFor(GeneratedQuestion q) => extraKeypadCharsFor(q);

/// The extra keys of a walk-through step's pad: what the step's own
/// answer can need, not the question's. A whole-number step inside a
/// fraction question gets no "/" key, and a fraction step inside a
/// whole-number question gets one. The key set follows the step's
/// format and its choices, never the answer alone, and the minus key
/// shows whenever the question has one, so it cannot give a sign away.
///
/// Exposed for unit tests.
List<String> stepKeypadCharsFor(WalkthroughStep step, GeneratedQuestion q) {
  const order = ['−', '+', '.', '/', ' ', ':', 'R'];
  final present = <String>{
    ...switch (step.answerFormat) {
      AnswerFormat.fraction => const ['/'],
      AnswerFormat.mixedNumber => const ['/', ' '],
      AnswerFormat.decimal => const ['.'],
      _ => const <String>[],
    },
    // Not for a question answered in words: that is a hyphen
    // ("twenty-three").
    if (q.answerFormat != AnswerFormat.string &&
        extraKeypadCharsFor(q).contains('−'))
      '−',
  };
  for (final choice in [step.answer, ...step.distractors]) {
    for (final raw in choice.split('')) {
      final c = raw == '-' ? '−' : raw;
      if (order.contains(c)) present.add(c);
    }
  }
  return [
    for (final c in order)
      if (present.contains(c)) c,
  ];
}

// ---------------------------------------------------------------------------
// Celebration overlays
// ---------------------------------------------------------------------------

/// Centres a card over the question with a dim scrim and a springy scale-in.
class _CenteredCard extends StatelessWidget {
  const _CenteredCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: ColoredBox(
          color: Colors.black.withValues(alpha: 0.25),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 450),
                curve: Curves.elasticOut,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Material(color: Colors.transparent, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The band-crossing celebration — bigger than a routine payout: a star
/// badge, the "you learned something new" headline, and the bonus amount.
class _BandBonusBurst extends StatelessWidget {
  const _BandBonusBurst({required this.bonus});

  final BandCrossingBonus bonus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final name = findConceptById(bonus.conceptId)?.name ?? bonus.conceptId;
    return Card(
      color: theme.colorScheme.surfaceContainerLowest,
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: palette.coinGold, width: 3),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.stars_rounded, color: palette.coinGold, size: 64),
            const SizedBox(height: 8),
            Text(
              bandBonusHeadline(bonus.band),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: palette.coinGoldDeep,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              name,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            CoinAmount(
              amount: bonus.coins,
              prefix: '+',
              iconSize: 34,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: palette.coinGoldDeep,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'bonus coins',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Diagram + prompt-card layout
// ---------------------------------------------------------------------------

enum _QuestionSlot { diagram, card }

/// Sequential two-slot layout: the prompt card is measured first at its
/// natural size (capped, so a long prompt can never crush the diagram),
/// then the diagram gets everything that remains, scaled down if it has
/// to be. Measured the other way around, a four-line prompt ran out of
/// room and was drawn over the first answer, while a diagram under a short
/// prompt stayed small beside empty space. The pair is vertically centred
/// when both fit with room to spare.
class _DiagramThenCardLayout extends MultiChildLayoutDelegate {
  /// The most of the height the card may take before it scrolls.
  static const _cardShare = 0.62;

  static const _gap = 16.0;

  @override
  void performLayout(Size size) {
    final cardSize = layoutChild(
      _QuestionSlot.card,
      BoxConstraints(
        // The card stretches to the full width (matching the old
        // stretched Column).
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height * _cardShare,
      ),
    );
    final diagramSize = layoutChild(
      _QuestionSlot.diagram,
      BoxConstraints(
        maxWidth: size.width,
        maxHeight: (size.height - cardSize.height - _gap).clamp(
          0.0,
          size.height,
        ),
      ),
    );
    final used = diagramSize.height + _gap + cardSize.height;
    final top = ((size.height - used) / 2).clamp(0.0, size.height);
    positionChild(
      _QuestionSlot.diagram,
      Offset((size.width - diagramSize.width) / 2, top),
    );
    positionChild(
      _QuestionSlot.card,
      Offset(0, top + diagramSize.height + _gap),
    );
  }

  @override
  bool shouldRelayout(_DiagramThenCardLayout oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Shared sub-widgets
// ---------------------------------------------------------------------------

class _PromptCard extends StatelessWidget {
  const _PromptCard({
    required this.prompt,
    this.compact = false,
    this.overKeypad = false,
    this.step = false,
  });

  final String prompt;

  /// A walk-through step: a few words under a diagram that needs the
  /// room, so smaller type and a slimmer card.
  final bool step;

  /// True when a diagram shares the screen with the card: the card has
  /// less height to work with, so the step-down to the smaller text
  /// size kicks in earlier (a ~110-char prompt at headline size clipped
  /// behind the keypad next to a tall diagram).
  final bool compact;

  /// True when the keypad takes the lower half of the screen as well: a
  /// prompt of more than one line then gets the smaller type and a slimmer
  /// card, or the diagram above it shrinks to nothing.
  final bool overKeypad;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final text = Theme.of(context).textTheme;
      // Long word problems step down a text size so four-line prompts fit
      // above the keypad instead of scrolling out of view mid-word.
      // So does a prompt whose diagram has little height to share: the
      // picture is what the question is about.
      final tight =
          compact &&
          (overKeypad || box.maxHeight < _crowdedHeight) &&
          // On the smallest phones even a few words wrap at the big size.
          (prompt.length > (box.maxHeight < 180 ? 14 : 24) ||
              prompt.contains('\n'));
      final small = step || tight || prompt.length > (compact ? 76 : 120);
      // Then down again for the bundled stories, some of them six hundred
      // characters long, until one fits the height there is.
      final looks = [
        (
          style: small ? text.titleLarge! : text.headlineMedium!,
          slim: step || tight,
        ),
        for (final size in const [22.0, 19.0, 17.0])
          (style: text.titleLarge!.copyWith(fontSize: size), slim: true),
      ];
      for (final look in looks) {
        if (_heightOf(context, look.style, look.slim, box) <= box.maxHeight) {
          // The scroll view is only a safety net here (a blank or a root is
          // a little taller than the text measured), and doesn't clip, so
          // the speaker can sit outside the card's corner.
          return SingleChildScrollView(
            clipBehavior: Clip.none,
            child: _card(context, look.style, box, slim: look.slim),
          );
        }
      }
      return Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          primary: true,
          // Clipped, so the story never runs over the answers; the room
          // around the card is for its speaker.
          padding: const EdgeInsets.only(top: 18, left: 12, right: 8),
          child: _card(
            context,
            looks.last.style,
            box,
            slim: true,
            scrolls: true,
          ),
        ),
      );
    },
  );

  /// A card offered less than this shares a pane under 480 dp with its
  /// diagram (see [_DiagramThenCardLayout]).
  static const double _crowdedHeight = 480 * _DiagramThenCardLayout._cardShare;

  static EdgeInsets _padding({required bool slim, required bool step}) =>
      EdgeInsets.symmetric(
        vertical: slim ? 12 : 24,
        horizontal: step ? 16 : 20,
      );

  static const _cardMargin = 8.0;

  double _heightOf(
    BuildContext context,
    TextStyle style,
    bool slim,
    BoxConstraints box,
  ) {
    final padding = _padding(slim: slim, step: step);
    final width = _textWidth(box, slim: slim);
    final painter = TextPainter(
      text: TextSpan(
        text: keepEquationsTogether(
          prompt,
          fits: _fitsLine(context, style, width),
        ),
        style: style.copyWith(fontWeight: FontWeight.bold),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final height = painter.height + padding.vertical + _cardMargin;
    painter.dispose();
    return height;
  }

  double _textWidth(BoxConstraints box, {required bool slim}) =>
      box.maxWidth - _padding(slim: slim, step: step).horizontal - _cardMargin;

  /// Whether a run of the prompt fits on one line of the card.
  bool Function(String) _fitsLine(
    BuildContext context,
    TextStyle style,
    double width,
  ) => (run) {
    final painter = TextPainter(
      text: TextSpan(
        text: run,
        style: style.copyWith(fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    // A root's sign and an answer box are wider than their letters.
    final extra = '√∛_'.split('').any(run.contains) ? 40 : 0;
    final fits = painter.width + extra <= width;
    painter.dispose();
    return fits;
  };

  Widget _card(
    BuildContext context,
    TextStyle style,
    BoxConstraints box, {
    required bool slim,
    bool scrolls = false,
  }) {
    final radius = BorderRadius.circular(12);
    // The speaker sits on the card's top-left corner, half outside it, so
    // the text stays centred and the button is still a full 40 dp target.
    return Stack(
      // Passthrough, not the default loose fit: the card must take the
      // width it is given (full width on a tablet), not shrink to its text
      // while the speaker stays pinned to the far edge.
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        SpeakingRing(
          itemId: 'prompt',
          borderRadius: radius,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: radius),
            child: Padding(
              padding: _padding(slim: slim, step: step),
              child: SpokenWords(
                prompt,
                itemId: 'prompt',
                equationFits: _fitsLine(
                  context,
                  style,
                  // The scrolling card has room for its speaker beside it.
                  _textWidth(box, slim: slim) - (scrolls ? 20 : 0),
                ),
                style: style.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        Positioned(
          // On a slim card the speaker sits further out: at the usual
          // offsets it covered the first letter of a prompt whose first
          // line filled the card.
          top: slim ? -18 : -12,
          left: slim ? -16 : -10,
          child: SpeakerChip(
            items: [SpeechItem('prompt', prompt)],
            tooltip: 'Hear the question',
            solid: true,
          ),
        ),
      ],
    );
  }
}

/// An answer. One made of words has a speaker beside it, outside the button,
/// so a child can hear it before choosing without a slip of the finger
/// choosing it; a number doesn't need one. When any answer in the set has a
/// speaker, every answer keeps the [speakerSlot] so the buttons line up.
class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.itemId,
    required this.speakerSlot,
    required this.onTap,
    this.expand = false,
    this.slim = false,
    this.look = _ChoiceLook.normal,
  });

  final String label;
  final String itemId;
  final bool speakerSlot;
  final VoidCallback onTap;
  final _ChoiceLook look;

  /// Take the height the pane gives (a phone on its side) instead of the
  /// button's own.
  final bool expand;

  /// A low button that still grows when its words need two lines.
  final bool slim;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget button = SpeakingRing(
      itemId: itemId,
      borderRadius: BorderRadius.circular(32),
      child: OutlinedButton(
        onPressed: look == _ChoiceLook.off ? null : onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            vertical: switch ((expand, slim)) {
              (true, _) => 4,
              (_, true) => 7,
              _ => 18,
            },
            horizontal: 20,
          ),
          textStyle: theme.textTheme.headlineSmall,
          // The ghost: the one choice left to tap after a missed step.
          side: look == _ChoiceLook.ghost
              ? const BorderSide(color: kStepActive, width: 3)
              : null,
          backgroundColor: look == _ChoiceLook.ghost ? kStepActiveGlow : null,
        ),
        child: SpokenWords(
          label,
          itemId: itemId,
          textAlign: TextAlign.center,
        ),
      ),
    );
    if (expand) button = SizedBox.expand(child: button);
    if (!speakerSlot) return button;
    return Row(
      crossAxisAlignment: expand
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 36,
          child: hasReadableWords(label)
              ? Center(
                  child: SpeakerChip(
                    items: [SpeechItem(itemId, label)],
                    tooltip: 'Hear this answer',
                  ),
                )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(child: button),
      ],
    );
  }
}

/// How a choice is drawn.
enum _ChoiceLook {
  normal,

  /// Not available: struck out on the second try, or not the answer once
  /// a missed step shows its ghost.
  off,

  /// The answer of a missed step, glowing: tap it to go on.
  ghost,
}

enum _BannerTone { together, solo, neutral }

/// The strip above the prompt during a second try, a walk-through or the
/// unassisted redo, with one dot per step.
class _PhaseBanner extends StatelessWidget {
  const _PhaseBanner({
    required this.text,
    required this.tone,
    this.steps = 0,
    this.current = 0,
  });

  final String text;
  final _BannerTone tone;

  /// Progress dots: [steps] of them, those before [current] done.
  final int steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (fill, ink) = switch (tone) {
      _BannerTone.together => (kStepAskingSoft, const Color(0xFF7A4A00)),
      _BannerTone.solo => (const Color(0xFFDDF3EE), const Color(0xFF0E6E62)),
      _BannerTone.neutral => (
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurface,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // Shrinks to fit beside the dots; never cut off with an ellipsis.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                text,
                maxLines: 1,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ),
          ),
          for (var i = 0; i < steps; i++)
            Container(
              key: ValueKey('step-dot-$i'),
              margin: const EdgeInsets.only(left: 5),
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < current
                    ? kStepWorked
                    : i == current
                    ? theme.colorScheme.surfaceContainerLowest
                    : const Color(0xFFE5C98F),
                border: i == current
                    ? Border.all(color: kStepAsking, width: 3)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

/// The answer box of a typed walk-through step: what has been typed, or
/// after a miss the answer as a faint ghost to copy.
class _StepAnswerBox extends StatelessWidget {
  const _StepAnswerBox({required this.typed, required this.ghost});

  final String typed;
  final String ghost;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 130),
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kStepActive, width: 3),
        boxShadow: const [BoxShadow(color: kStepActiveGlow, spreadRadius: 4)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            typed.isEmpty ? ghost : typed.replaceAll(' ', ' and '),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: typed.isEmpty ? kStepGhost : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
