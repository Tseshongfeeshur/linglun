// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;
import 'dart:ui' show clampDouble, lerpDouble;

import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart'
    hide
        PredictiveBackFullscreenPageTransitionsBuilder,
        PredictiveBackPageTransitionsBuilder;

/// Used by [PageTransitionsTheme] to define a [MaterialPageRoute] page
/// transition animation that looks like the default page transition used on
/// Android U and above when using predictive back.
///
/// Predictive back is only supported on Android U and above, and if this
/// [PageTransitionsBuilder] is used by any other platform, it will fall back to
/// [FadeForwardsPageTransitionsBuilder].
///
/// When used on Android U and above, animates along with the back gesture to
/// reveal the destination route. Can be canceled by dragging back towards the
/// edge of the screen.
///
/// See also:
///
///  * [PredictiveBackFullscreenPageTransitionsBuilder], which is another
///    variant of Android's predictive back page transition.
///  * [FadeForwardsPageTransitionsBuilder], which defines the default page transition
///    that's similar to the one provided in Android 16.
///  * [ZoomPageTransitionsBuilder], which defines the default page transition
///    that's similar to the one provided in Android 10.
///  * [OpenUpwardsPageTransitionsBuilder], which defines a page transition
///    that's similar to the one provided by Android 9.
///  * [FadeUpwardsPageTransitionsBuilder], which defines a page transition
///    that's similar to the one provided by Android 8.
///  * [CupertinoPageTransitionsBuilder], which defines a horizontal page
///    transition that matches native iOS page transitions.
///  * [PageRoute.allowSnapshotting], which enables or disables snapshotting on
///    a per route basis similar to the `allowSnapshotting` parameter.
///  * https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back#shared-element-transition,
///    which is the Android spec for this page transition, called the Shared
///    Element page transition.
class const PredictiveBackPageTransitionsBuilder({
  /// The color of the scrim (background) when the predictive back transition is
  /// not supported.
  ///
  /// If not provided, the background color of a default
  /// [FadeForwardsPageTransitionsBuilder] will be used.
  final Color? fallbackColor,

  /// Whether page transitions will prefer to animate a snapshot of the entering
  /// and exiting routes.
  ///
  /// If not specified, defaults to true.
  ///
  /// When this value is true, page transitions will snapshot the entering and
  /// exiting routes. These snapshots are then animated in place of the
  /// underlying widgets to improve performance of the transition.
  ///
  /// Generally this means that animations that occur on the entering/exiting route
  /// while the route animation plays may appear frozen - unless they are a hero
  /// animation or something that is drawn in a separate overlay.
  final bool allowSnapshotting = true,
}) extends PageTransitionsBuilder {
  /// Creates an instance of a [PageTransitionsBuilder] that matches Android U's
  /// predictive back transition.
  this;

  @override
  Duration get transitionDuration => const Duration(
    milliseconds: FadeForwardsPageTransitionsBuilder.kTransitionMilliseconds,
  );

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _PredictiveBackGestureDetector(
      route: route,
      builder:
          (
            BuildContext context,
            _PredictiveBackPhase phase,
            PredictiveBackEvent? startBackEvent,
            PredictiveBackEvent? currentBackEvent,
          ) {
            // Only do a predictive back transition when the user is performing a
            // pop gesture. Otherwise, for things like button presses or other
            // programmatic navigation, fall back to
            // FadeForwardsPageTransitionsBuilder.
            final _BackGesture? gesture = _BackGesture.of(route);
            if (route.popGestureInProgress && gesture != null) {
              return _PredictiveBackSharedElementPageTransition(
                gesture: gesture,
                isClosing: gesture.route == route,
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                child: child,
              );
            }

            return FadeForwardsPageTransitionsBuilder(
              allowSnapshotting: allowSnapshotting,
              backgroundColor: fallbackColor,
            ).buildTransitions(
              route,
              context,
              animation,
              secondaryAnimation,
              child,
            );
          },
    );
  }
}

/// Used by [PageTransitionsTheme] to define a [MaterialPageRoute] page
/// transition animation that looks like Android's Full Screen page transition.
///
/// Predictive back is only supported on Android U and above, and if this
/// [PageTransitionsBuilder] is used by any other platform, it will fall back to
/// [ZoomPageTransitionsBuilder].
///
/// When used on Android U and above, animates along with the back gesture to
/// reveal the destination route. Can be canceled by dragging back towards the
/// edge of the screen.
///
/// See also:
///
///  * [PredictiveBackPageTransitionsBuilder], which is the default Android
///    predictive back page transition.
///  * [FadeForwardsPageTransitionsBuilder], which defines the default page
///  transition that's similar to the one provided in Android 16.
///  * [ZoomPageTransitionsBuilder], which defines the default page transition
///    that's similar to the one provided in Android 10.
///  * [OpenUpwardsPageTransitionsBuilder], which defines a page transition
///    that's similar to the one provided by Android 9.
///  * [FadeUpwardsPageTransitionsBuilder], which defines a page transition
///    that's similar to the one provided by Android 8.
///  * [CupertinoPageTransitionsBuilder], which defines a horizontal page
///    transition that matches native iOS page transitions.
///  * https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back#full-screen-surfaces,
///    which is the native Android docs for this page transition.
class const PredictiveBackFullscreenPageTransitionsBuilder({
  /// The color of the scrim (background) when the predictive back transition is
  /// not supported.
  ///
  /// If not provided, the background color of a default
  /// [ZoomPageTransitionsBuilder] will be used.
  final Color? fallbackColor,
}) extends PageTransitionsBuilder {
  /// Creates an instance of a [PageTransitionsBuilder] that matches Android U's
  /// full screen predictive back transition.
  this;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _PredictiveBackGestureDetector(
      route: route,
      builder:
          (
            BuildContext context,
            _PredictiveBackPhase phase,
            PredictiveBackEvent? startBackEvent,
            PredictiveBackEvent? currentBackEvent,
          ) {
            // Only do a predictive back transition when the user is performing a
            // pop gesture. Otherwise, for things like button presses or other
            // programmatic navigation, fall back to ZoomPageTransitionsBuilder.
            if (route.popGestureInProgress) {
              return _PredictiveBackFullscreenPageTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                getIsCurrent: () => route.isCurrent,
                phase: phase,
                child: child,
              );
            }

            return ZoomPageTransitionsBuilder(backgroundColor: fallbackColor)
                .buildTransitions(
                  route,
                  context,
                  animation,
                  secondaryAnimation,
                  child,
                );
          },
    );
  }
}

typedef _PredictiveBackGestureDetectorWidgetBuilder = Widget Function(
  BuildContext context,
  _PredictiveBackPhase phase,
  PredictiveBackEvent? startBackEvent,
  PredictiveBackEvent? currentBackEvent,
);

/// The phases of a predictive back gesture.
enum _PredictiveBackPhase() {
  /// There is no active predictive back gesture in progress.
  idle,

  /// The user pointer has contacted the screen.
  start,

  /// The user pointer has moved.
  update,

  /// The user pointer has released in a position in which Android has
  /// determined that the back gesture is successful and the current route
  /// should be popped.
  commit,

  /// The user pointer has released in a position in which Android has
  /// determined that the back gesture should be canceled and the original route
  /// should be shown.
  cancel,
}

class const _PredictiveBackGestureDetector({
  required final PageRoute<dynamic> route,
  required final _PredictiveBackGestureDetectorWidgetBuilder builder,
}) extends StatefulWidget {
  @override
  State<_PredictiveBackGestureDetector> createState() =>
      _PredictiveBackGestureDetectorState();
}

class _PredictiveBackGestureDetectorState()
    extends State<_PredictiveBackGestureDetector>
    with WidgetsBindingObserver {
  /// True when the predictive back gesture is enabled.
  bool get _isEnabled {
    return widget.route.isCurrent && widget.route.popGestureEnabled;
  }

  _PredictiveBackPhase get phase => _phase;
  _PredictiveBackPhase _phase = _PredictiveBackPhase.idle;
  set phase(_PredictiveBackPhase phase) {
    if (_phase != phase && mounted) {
      setState(() => _phase = phase);
    }
  }

  /// The back event when the gesture first started.
  PredictiveBackEvent? get startBackEvent => _startBackEvent;
  PredictiveBackEvent? _startBackEvent;
  set startBackEvent(PredictiveBackEvent? startBackEvent) {
    if (_startBackEvent != startBackEvent && mounted) {
      setState(() => _startBackEvent = startBackEvent);
    }
  }

  /// The most recent back event during the gesture.
  PredictiveBackEvent? get currentBackEvent => _currentBackEvent;
  PredictiveBackEvent? _currentBackEvent;
  set currentBackEvent(PredictiveBackEvent? currentBackEvent) {
    if (_currentBackEvent != currentBackEvent && mounted) {
      setState(() => _currentBackEvent = currentBackEvent);
    }
  }

  // Begin WidgetsBindingObserver.

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    phase = _PredictiveBackPhase.start;
    final bool gestureInProgress = !backEvent.isButtonEvent && _isEnabled;
    if (!gestureInProgress) {
      return false;
    }

    _BackGesture.start(widget.route, backEvent);
    widget.route.handleStartBackGesture(progress: 1 - backEvent.progress);
    startBackEvent = currentBackEvent = backEvent;
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {
    phase = _PredictiveBackPhase.update;

    _BackGesture.of(widget.route)?.update(backEvent);
    widget.route.handleUpdateBackGestureProgress(
      progress: 1 - backEvent.progress,
    );
    currentBackEvent = backEvent;
  }

  @override
  void handleCancelBackGesture() {
    phase = _PredictiveBackPhase.cancel;

    _BackGesture.of(widget.route)?.release(_PredictiveBackPhase.cancel);
    widget.route.handleCancelBackGesture();
    startBackEvent = currentBackEvent = null;
  }

  @override
  void handleCommitBackGesture() {
    phase = _PredictiveBackPhase.commit;

    _BackGesture.of(widget.route)?.release(_PredictiveBackPhase.commit);
    widget.route.handleCommitBackGesture();
    startBackEvent = currentBackEvent = null;
  }

  // End WidgetsBindingObserver.

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _PredictiveBackPhase effectivePhase =
        widget.route.popGestureInProgress ? phase : _PredictiveBackPhase.idle;
    return widget.builder(
      context,
      effectivePhase,
      startBackEvent,
      currentBackEvent,
    );
  }
}

// The interpolator that Android applies to the gesture progress before moving
// anything (`Interpolators.BACK_GESTURE`).
const Curve _kGestureCurve = Cubic(0.1, 0.1, 0.0, 1.0);

/// The state of one predictive back gesture, shared by the route being popped
/// and the route underneath it, which must move in lockstep.
class _BackGesture._(final PageRoute<dynamic> route, PredictiveBackEvent event)
    extends ChangeNotifier {
  this
    : swipeEdge = event.swipeEdge,
      startTouchY = event.touchOffset?.dy,
      currentTouchY = event.touchOffset?.dy,
      progress = event.progress;

  // The latest gesture of each navigator, for the route underneath.
  static final _latest = Expando<_BackGesture>();

  // Each popped route keeps its own gesture, because another gesture can start
  // while it is still animating out.
  static final _closing = Expando<_BackGesture>();

  static _BackGesture? of(PageRoute<dynamic> route) {
    final NavigatorState? navigator = route.navigator;
    return _closing[route] ?? (navigator == null ? null : _latest[navigator]);
  }

  static void start(PageRoute<dynamic> route, PredictiveBackEvent event) {
    final NavigatorState navigator = route.navigator!;
    final gesture = _BackGesture._(route, event);
    _latest[navigator] = gesture;
    _closing[route] = gesture;

    // Forget the gesture once the navigator is done with it, including the
    // commit or cancel animation.
    final ValueNotifier<bool> inProgress =
        navigator.userGestureInProgressNotifier;
    void handleChange() {
      if (!inProgress.value) {
        inProgress.removeListener(handleChange);
        if (_latest[navigator] == gesture) {
          _latest[navigator] = null;
        }
        if (_closing[route] == gesture) {
          _closing[route] = null;
        }
        gesture.dispose();
      }
    }

    inProgress.addListener(handleChange);
  }

  final SwipeEdge swipeEdge;

  // In physical pixels, as sent by the platform.
  final double? startTouchY;
  double? currentTouchY;

  double progress;
  _PredictiveBackPhase phase = _PredictiveBackPhase.start;

  // Progress per second, after interpolation.
  var _velocity = 0.0;
  Duration _timeStamp = SchedulerBinding.instance.currentSystemFrameTimeStamp;

  void update(PredictiveBackEvent event) {
    final Duration now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final double seconds =
        (now - _timeStamp).inMicroseconds / Duration.microsecondsPerSecond;
    if (seconds > 0.0) {
      _velocity =
          (_kGestureCurve.transform(event.progress) -
              _kGestureCurve.transform(progress)) /
          seconds;
      _timeStamp = now;
    }
    progress = event.progress;
    currentTouchY = event.touchOffset?.dy;
    phase = _PredictiveBackPhase.update;
    notifyListeners();
  }

  void release(_PredictiveBackPhase releasePhase) {
    phase = releasePhase;
    notifyListeners();
  }
}

/// Android's predictive back page shared element transition.
///
/// This follows the system's cross-activity back animation
/// (`CrossActivityBackAnimation` in the Android Open Source Project, as of
/// Android 17). It builds
/// both the route being popped and the route underneath it.
///
/// See also:
///
///  * <https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back#shared-element-transition>,
///    which is the Android spec for this transition.
class const _PredictiveBackSharedElementPageTransition({
  required final _BackGesture gesture,

  /// Whether this is the route being popped, as opposed to the one underneath.
  required final bool isClosing,
  required final Animation<double> animation,
  required final Animation<double> secondaryAnimation,
  required final Widget child,
}) extends StatelessWidget {
  static const _kMinScale = 0.85;
  static const _kEnteringStartScale = 0.95;
  static const _kMargin = 8.0;
  static const _kEnteringStartOffset = 96.0;
  static const _kScrimOpacityLight = 0.2;
  static const _kScrimOpacityDark = 0.8;

  // The closing route is fully transparent after this fraction of the commit.
  static const _kCommitFadeEnd = 0.2;

  // A fallback corner radius used when the display corner radii are
  // unavailable (e.g., on Android API levels below 31, iOS, and other
  // platforms). This is a best-guess value that looks reasonable on most
  // devices.
  // See https://github.com/flutter/flutter/issues/97349.
  static const _kDeviceBorderRadius = 32.0;

  // The extra shrink and bounce back that a fling gives both routes after
  // commit.
  double _flingScale(double gestureValue, double commit) {
    double startVelocity = gesture._velocity * 100.0 * (1.0 - _kMinScale) * 2.0;
    if (gestureValue < 0.1) {
      startVelocity = math.max(startVelocity, 120.0);
    }
    final simulation = SpringSimulation(
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 200.0,
        ratio: 0.75,
      ),
      100.0,
      100.0,
      -clampDouble(startVelocity, 0.0, 1000.0),
    );
    final double seconds =
        commit *
        FadeForwardsPageTransitionsBuilder.kTransitionMilliseconds /
        1000.0;
    return math.min(simulation.x(seconds) / 100.0, 1.0);
  }

  // The vertical shift that follows the finger. It never brings a shrunk page
  // closer than _kMargin to the top or bottom of the screen.
  double _yShift(double height, double scale, double devicePixelRatio) {
    final double? start = gesture.startTouchY;
    final double? current = gesture.currentTouchY;
    if (start == null || current == null) {
      return 0.0;
    }
    final double delta = (current - start) / devicePixelRatio;
    final double halfHeight = height / 2.0;
    final double ratio = math.min(delta.abs(), halfHeight) / halfHeight;
    final double maxShift = math.max(
      0.0,
      (height - height * scale) / 2.0 - _kMargin,
    );
    return delta.sign * maxShift * Curves.decelerate.transform(ratio);
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final BorderRadius? displayRadii = MediaQuery.displayCornerRadiiOf(context);
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final Color backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        gesture,
        animation,
        secondaryAnimation,
      ]),
      child: child,
      builder: (BuildContext context, Widget? child) {
        // The value of the popped route's controller, 1.0 being fully shown.
        final double value = isClosing
            ? animation.value
            : secondaryAnimation.value;
        // The underneath route's part is over once the popped route is gone.
        // The value is also 0.0 while a gesture is dragged all the way.
        final bool isFinished =
            !isClosing &&
            value == 0.0 &&
            (gesture.phase == _PredictiveBackPhase.commit ||
                gesture.progress < 1.0);

        // The raw gesture progress to lay out for, and how far along the commit
        // animation is.
        double raw = 1.0 - value;
        var commit = 0.0;
        switch (gesture.phase) {
          case _PredictiveBackPhase.commit:
            raw = gesture.progress;
            commit = 1.0 - value;
          case _PredictiveBackPhase.cancel:
            // The route's controller returns linearly. Decelerate instead, like
            // the system's spring, and do so before applying the gesture curve.
            if (gesture.progress > 0.0) {
              final double returned = clampDouble(
                1.0 - raw / gesture.progress,
                0.0,
                1.0,
              );
              raw =
                  gesture.progress *
                  (1.0 - Curves.easeOutCubic.transform(returned));
            }
          case _PredictiveBackPhase.idle:
          case _PredictiveBackPhase.start:
          case _PredictiveBackPhase.update:
            break;
        }

        final double progress = _kGestureCurve.transform(
          clampDouble(raw, 0.0, 1.0),
        );
        final double gestureScale = lerpDouble(1.0, _kMinScale, progress)!;
        final double yShift = _yShift(
          size.height,
          gestureScale,
          devicePixelRatio,
        );

        // The route underneath starts smaller, so that its own rounded corners
        // stay inside of the screen's.
        final double cornerRadius =
            displayRadii?.topLeft.y ?? _kDeviceBorderRadius;
        final double enteringScale = math.min(
          _kEnteringStartScale,
          (size.height - 2.0 * cornerRadius) / size.height,
        );
        final double enteringOffset = math.max(
          size.width * enteringScale * (1.0 - _kMinScale),
          _kEnteringStartOffset,
        );

        // Offsets are of the page's center from the center of the screen.
        var offset = Offset(switch ((isClosing, gesture.swipeEdge)) {
          (false, _) => -enteringOffset,
          // Shrink towards the right edge, keeping a margin.
          (true, SwipeEdge.left) =>
            (size.width * (1.0 - _kMinScale) / 2.0 - _kMargin) * progress,
          // Shrink into the middle.
          (true, SwipeEdge.right) => 0.0,
        }, yShift);
        double scale = isClosing ? gestureScale : enteringScale * gestureScale;
        var opacity = 1.0;

        if (commit > 0.0) {
          final double eased = Curves.easeInOutCubicEmphasized.transform(
            commit,
          );
          final double endX = isClosing
              ? offset.dx +
                    size.width * (1.0 - gestureScale) / 2.0 +
                    _kEnteringStartOffset
              : 0.0;
          offset = Offset.lerp(offset, Offset(endX, 0.0), eased)!;
          scale =
              lerpDouble(scale, 1.0, eased)! * _flingScale(progress, commit);
          if (isClosing) {
            opacity = math.max(1.0 - commit / _kCommitFadeEnd, 0.0);
          }
        }

        final Widget page = Transform.translate(
          offset: isFinished ? Offset.zero : offset,
          child: Transform.scale(
            scale: isFinished ? 1.0 : scale,
            child: Opacity(
              opacity: opacity,
              child: ClipRRect(
                borderRadius: isFinished
                    ? BorderRadius.zero
                    : displayRadii ??
                          BorderRadius.circular(
                            _kDeviceBorderRadius * progress,
                          ),
                child: child,
              ),
            ),
          ),
        );

        if (isClosing) {
          return page;
        }

        // Painted below the popped route: a background, this page, then the
        // scrim that dims both.
        final double scrimOpacity = isDark
            ? _kScrimOpacityDark
            : _kScrimOpacityLight;
        return Stack(
          fit: StackFit.passthrough,
          children: <Widget>[
            if (!isFinished)
              Positioned.fill(child: ColoredBox(color: backgroundColor)),
            KeyedSubtree(key: const ValueKey<String>('page'), child: page),
            if (!isFinished)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Color.fromRGBO(
                      0,
                      0,
                      0,
                      scrimOpacity * (1.0 - commit),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Android's predictive back page transition for full screen surfaces.
///
/// See also:
///
///  * <https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back#full-screen-surfaces>,
///    which is the Android spec for this transition.
class const _PredictiveBackFullscreenPageTransition({
  required final Animation<double> animation,
  required final Animation<double> secondaryAnimation,
  required final ValueGetter<bool> getIsCurrent,
  required final _PredictiveBackPhase phase,
  required final Widget child,
}) extends StatefulWidget {
  @override
  State<_PredictiveBackFullscreenPageTransition> createState() =>
      _PredictiveBackFullscreenPageTransitionState();
}

class _PredictiveBackFullscreenPageTransitionState()
    extends State<_PredictiveBackFullscreenPageTransition> {
  // These values were eyeballed to match the Android spec for the Full Screen
  // page transition:
  // https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back#full-screen-surfaces
  static const _kScaleStart = 1.0;
  static const _kScaleCommit = 0.95;
  static const _kOpacityFullyOpened = 1.0;
  static const _kOpacityStartTransition = 0.95;
  // The point at which the drag would cause a commit instead of a cancel if it
  // were released.
  static const _kCommitAt = 0.65;
  static const double _kWeightPreCommit = _kCommitAt;
  static const double _kWeightPostCommit = 1 - _kWeightPreCommit;
  static const _kScreenWidthDivisionFactor = 20.0;
  static const _kXShiftAdjustment = 8.0;
  static const _kCommitDuration = Duration(milliseconds: 100);

  final Animatable<double> _primaryOpacityTween = Tween<double>(
    begin: _kOpacityStartTransition,
    end: _kOpacityFullyOpened,
  );

  final Animatable<double> _primaryScaleTween = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: _kScaleStart, end: _kScaleStart),
        weight: _kWeightPreCommit,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: _kScaleCommit, end: _kScaleStart),
        weight: _kWeightPostCommit,
      ),
    ],
  );

  final _secondaryScaleTweenCurrent = ConstantTween<double>(_kScaleStart);
  final _secondaryTweenScale = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: _kScaleCommit, end: _kScaleStart),
        weight: _kWeightPreCommit,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: _kScaleStart, end: _kScaleStart),
        weight: _kWeightPostCommit,
      ),
    ],
  );

  final _secondaryOpacityTweenCurrent = ConstantTween<double>(
    _kOpacityFullyOpened,
  );
  final _secondaryOpacityTween = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: _kOpacityFullyOpened,
          end: _kOpacityStartTransition,
        ),
        weight: _kWeightPreCommit,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: _kOpacityFullyOpened,
          end: _kOpacityFullyOpened,
        ),
        weight: _kWeightPostCommit,
      ),
    ],
  );

  late Animatable<Offset> _primaryPositionTween;
  late Animatable<Offset> _secondaryPositionTween;
  late Animatable<Offset> _secondaryCurrentPositionTween;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final double screenWidth = MediaQuery.widthOf(context);
    final double xShift =
        (screenWidth / _kScreenWidthDivisionFactor) - _kXShiftAdjustment;
    _primaryPositionTween = TweenSequence<Offset>(<TweenSequenceItem<Offset>>[
      TweenSequenceItem<Offset>(
        tween: Tween<Offset>(begin: Offset.zero, end: Offset.zero),
        weight: _kWeightPreCommit,
      ),
      TweenSequenceItem<Offset>(
        tween: Tween<Offset>(begin: Offset(xShift, 0.0), end: Offset.zero),
        weight: _kWeightPostCommit,
      ),
    ]);

    _secondaryCurrentPositionTween = ConstantTween<Offset>(Offset.zero);
    _secondaryPositionTween = Tween<Offset>(
      begin: Offset(xShift, 0.0),
      end: Offset.zero,
    );
  }

  Widget _secondaryAnimatedBuilder(BuildContext context, Widget? child) {
    final bool isCurrent = widget.getIsCurrent();

    return Transform.translate(
      offset: isCurrent
          ? _secondaryCurrentPositionTween.evaluate(widget.secondaryAnimation)
          : _secondaryPositionTween.evaluate(widget.secondaryAnimation),
      child: Transform.scale(
        scale: isCurrent
            ? _secondaryScaleTweenCurrent.evaluate(widget.secondaryAnimation)
            : _secondaryTweenScale.evaluate(widget.secondaryAnimation),
        child: Opacity(
          opacity: isCurrent
              ? _secondaryOpacityTweenCurrent.evaluate(
                  widget.secondaryAnimation,
                )
              : _secondaryOpacityTween.evaluate(widget.secondaryAnimation),
          child: child,
        ),
      ),
    );
  }

  Widget _primaryAnimatedBuilder(BuildContext context, Widget? child) {
    return Transform.translate(
      offset: _primaryPositionTween.evaluate(widget.animation),
      child: Transform.scale(
        scale: _primaryScaleTween.evaluate(widget.animation),
        // A slight change in opacity before reaching the commit point.
        child: Opacity(
          opacity: _primaryOpacityTween.evaluate(widget.animation),
          // A sudden fadeout at the commit point, driven by time and not the
          // gesture.
          child: AnimatedOpacity(
            opacity: switch (widget.phase) {
              _PredictiveBackPhase.commit => 0.0,
              _ => widget.animation.value < _kCommitAt ? 0.0 : 1.0,
            },
            duration: _kCommitDuration,
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.secondaryAnimation,
      builder: _secondaryAnimatedBuilder,
      child: AnimatedBuilder(
        animation: widget.animation,
        builder: _primaryAnimatedBuilder,
        child: ClipRRect(
          borderRadius:
              MediaQuery.displayCornerRadiiOf(context) ??
              const BorderRadius.all(
                Radius.circular(
                  _PredictiveBackSharedElementPageTransition
                      ._kDeviceBorderRadius,
                ),
              ),
          child: widget.child,
        ),
      ),
    );
  }
}
