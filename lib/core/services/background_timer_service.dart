import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'workout_rest_provider.dart';
import 'notification_service.dart';

class BackgroundTimerService with WidgetsBindingObserver {
  static final BackgroundTimerService instance =
      BackgroundTimerService._internal();
  factory BackgroundTimerService() => instance;
  BackgroundTimerService._internal();

  late WorkoutRestProvider _restProvider;
  bool _isInitialized = false;

  void initialize(WorkoutRestProvider restProvider) {
    if (_isInitialized) return;
    _restProvider = restProvider;
    WidgetsBinding.instance.addObserver(this);
    _restProvider.addListener(_onTimerUpdate);

    // Listen for relaunch command from overlay
    FlutterOverlayWindow.overlayListener.listen((data) {
      if (data == "RELAUNCH") {
        // Overlay click event logic: In a real app, you might use a platform channel
        // or a deep link to bring the app to the foreground.
        // flutter_overlay_window handles basic overlay interaction.
      }
    });

    _isInitialized = true;
  }

  void _onTimerUpdate() {
    if (!_isInitialized) return;
    if (_restProvider.isCompleted) {
      _stopBubble();
      NotificationService.instance.fireRestConclusionNotification();
    } else if (_restProvider.isActive) {
      _updateBubble();
    } else {
      // Idle (e.g., cancelled/stopped early via stopRest()) — dismiss bubble
      // without firing a false rest-concluded notification.
      _stopBubble();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (_restProvider.isActive) {
        _startBubble();
      }
    } else if (state == AppLifecycleState.resumed) {
      _stopBubble();
    }
  }

  Future<void> _startBubble() async {
    final hasPermission = await FlutterOverlayWindow.isPermissionGranted();
    if (!hasPermission) {
      // Do not launch a permission dialog while the app is entering background.
      return;
    }

    if (!await FlutterOverlayWindow.isActive()) {
      await FlutterOverlayWindow.showOverlay(
        enableDrag: true,
        overlayTitle: "Shadow Routine",
        overlayContent: "Rest Timer",
        flag: OverlayFlag.defaultFlag,
        visibility: NotificationVisibility.visibilityPublic,
        positionGravity: PositionGravity.right,
        height: 200,
        width: 200,
      );
    }
    _updateBubble();
  }

  void _updateBubble() {
    FlutterOverlayWindow.shareData(_restProvider.secondsRemaining);
  }

  Future<void> _stopBubble() async {
    if (await FlutterOverlayWindow.isActive()) {
      await FlutterOverlayWindow.closeOverlay();
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _restProvider.removeListener(_onTimerUpdate);
  }
}
