import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// How far below its place each word starts, as a share of the line height.
const double _riseShare = 0.35;

/// Shows a short text word by word: each word fades and rises a little after the one before.
///
/// For a headline moment: the welcome of an onboarding, the title of a result, a reward message. Not for
/// body text nor for anything the person reads often. Words follow each other at
/// [AppMotion.staggerInterval]; each one takes [AppMotion.medium]. The screen reader reads the whole text
/// at once. Under reduce motion the text shows in place.
class WordReveal extends StatefulWidget {
  const WordReveal(
    this.text, {
    super.key,
    this.style,
    this.alignment = WrapAlignment.start,
    this.delay = Duration.zero,
  });

  final String text;
  final TextStyle? style;

  /// How the lines align (start, center for a centered title).
  final WrapAlignment alignment;

  /// Wait before the first word, part of the same single animation.
  final Duration delay;

  @override
  State<WordReveal> createState() => _WordRevealState();
}

class _WordRevealState extends State<WordReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    // Created up front: creating it lazily in dispose would look up the context after it is gone.
    _controller;
  }

  List<CurvedAnimation> _words = const [];

  /// The words being revealed, split once per text (the build must not split a newer text).
  List<String> _shown = const [];
  bool _started = false;

  static List<String> _split(String text) =>
      text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reveal();
  }

  @override
  void didUpdateWidget(WordReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) _reveal();
  }

  void _disposeWords() {
    for (final word in _words) {
      word.dispose();
    }
    _words = const [];
  }

  /// Builds one animation per word of the current text and plays them (nothing under reduce motion).
  void _reveal() {
    _disposeWords();
    final words = _split(widget.text);
    _shown = words;
    if (context.reduceMotion) return;
    final motion = context.motion;
    final step = motion.staggerInterval;
    final total = widget.delay + step * words.length + motion.medium;
    _controller.duration = total;
    final whole = total.inMicroseconds;
    _words = [
      for (var i = 0; i < words.length; i++)
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            (widget.delay + step * i).inMicroseconds / whole,
            (widget.delay + step * i + motion.medium).inMicroseconds / whole,
            curve: motion.enter,
          ),
        ),
    ];
    _controller.forward(from: 0);
  }

  TextAlign get _textAlign => switch (widget.alignment) {
        WrapAlignment.center => TextAlign.center,
        WrapAlignment.end => TextAlign.end,
        WrapAlignment.start ||
        WrapAlignment.spaceBetween ||
        WrapAlignment.spaceAround ||
        WrapAlignment.spaceEvenly =>
          TextAlign.start,
      };

  @override
  void dispose() {
    _disposeWords();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_words.isEmpty) {
      return Text(widget.text, style: widget.style, textAlign: _textAlign);
    }
    final words = _shown;
    return Semantics(
      label: widget.text,
      child: ExcludeSemantics(
        child: Wrap(
          alignment: widget.alignment,
          children: [
            for (var i = 0; i < words.length; i++)
              FadeTransition(
                opacity: _words[i],
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, _riseShare),
                    end: Offset.zero,
                  ).animate(_words[i]),
                  child: Text(
                    i == words.length - 1 ? words[i] : '${words[i]} ',
                    style: widget.style,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
