import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Keeps every finger that lands on [child] for [child]'s own `Listener`.
///
/// The test screen's live area scrolls, so a finger on it would otherwise
/// start a drag of that scroll view, which then ignores every other finger
/// until the first one lifts (the multitouch test would never see a second
/// finger). An eager recognizer wins each pointer at once, so the scroll
/// view never takes it. It reads nothing itself.
class TouchCapture extends StatelessWidget {
  const TouchCapture({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    gestures: {
      EagerGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
            EagerGestureRecognizer.new,
            (_) {},
          ),
    },
    child: child,
  );
}
