import 'dart:async';
import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:salesiq_mobilisten_calls/salesiq_mobilisten_calls.dart';

/// A widget that shows the SalesIQ call status bar on Android.
///
/// The bar appears while a call is active, and it hides itself when no call
/// is active. The visitor can tap it to open the full call screen. On iOS, the
/// widget shows nothing.
///
/// The bar shows the call status and updates when the call state changes. It
/// uses the theme that [isDarkMode] sets.
///
/// Example:
/// ```dart
/// SalesIQAndroidCallStatusBarView(
///   isDarkMode: Theme.of(context).brightness == Brightness.dark,
/// )
/// ```
class SalesIQAndroidCallStatusBarView extends StatefulWidget {
  /// Whether the status bar uses the dark theme.
  ///
  /// Usually, you set it to match the current theme of your app.
  final bool isDarkMode;

  /// Creates a [SalesIQAndroidCallStatusBarView].
  ///
  /// Parameters:
  /// - [key]: The key that identifies this widget.
  /// - [isDarkMode]: Whether the status bar uses the dark theme.
  const SalesIQAndroidCallStatusBarView({super.key, required this.isDarkMode});

  /// Creates the state of this widget.
  ///
  /// The [SalesIQCallViewState] loads the native view and follows the call
  /// status.
  @override
  SalesIQCallViewState createState() => SalesIQCallViewState();
}

/// The state class for [SalesIQAndroidCallStatusBarView].
class SalesIQCallViewState extends State<SalesIQAndroidCallStatusBarView> {
  String? _viewType;
  Map<dynamic, dynamic>? _viewParams;
  bool _canShow = false;
  String? _error;
  late StreamSubscription<CallEvent> _callsEventSubscription;

  @override
  void initState() {
    super.initState();
    if (io.Platform.isAndroid) {
      _loadCallView();
      ZohoSalesIQCalls.currentState.then((state) {
        setState(() {
          _canShow = state.status.isCallActive;
        });
      });
      _callsEventSubscription = ZohoSalesIQCalls.events.listen((event) {
        if (event is CallStateChanged) {
          setState(() {
            _canShow = event.state.status.isCallActive;
          });
        }
      });
    }
  }

  Future<void> _loadCallView() async {
    try {
      final result = await ZohoSalesIQCalls.getStatusBarView(widget.isDarkMode);
      if (result['success'] == true && mounted) {
        setState(() {
          _viewType = result['viewType'] as String?;
          _viewParams = Map<dynamic, dynamic>.from(result);
        });
      } else {
        _handleError('Invalid view parameters');
      }
    } catch (e) {
      _handleError('Error loading call view: $e');
    }
  }

  void _handleError(String error) {
    if (mounted) {
      setState(() {
        _canShow = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isVisible = io.Platform.isAndroid &&
        _canShow &&
        _viewType != null &&
        _error == null;
    return Visibility(
        visible: isVisible,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 28,
            minWidth: 0,
            maxWidth: double.infinity,
          ),
          child: IntrinsicHeight(
            child: isVisible
                ? Stack(
                    children: [
                      ZohoSalesIQCalls.buildStatusBarView(
                        viewType: _viewType!,
                        params: _viewParams,
                      ),
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: () {
                            ZohoSalesIQCalls.enterFullScreenMode();
                          },
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                    ],
                  )
                : Container(),
          ),
        ));
  }

  @override
  void dispose() {
    _callsEventSubscription.cancel();
    super.dispose();
  }
}
