import 'package:flutter/material.dart';
import 'package:salesiq_mobilisten/salesiq_mobilisten.dart';

import '../routes.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui/ui.dart';
import 'catalog.dart';

String money(int amount) => '\$$amount';

/// (background, foreground) tint pair for a product's placeholder tile.
(Color, Color) tintFor(AppColors c, ProductTint tint) => switch (tint) {
      ProductTint.secondary => (c.tintSecondary, c.secondary),
      ProductTint.accent => (c.tintAccent, c.accent),
      ProductTint.primary => (c.tintPrimary, c.primary),
    };

/// Fires an SDK call, toasting failure; safe before the SDK is live.
void runSdk(String label, VoidCallback fn) {
  try {
    fn();
    if (label.isNotEmpty) showToast(label, ToastTone.success);
  } catch (e) {
    // Usually "SDK not initialized" before keys are added — keep the hint, but
    // append the real reason and log it so genuine failures aren't hidden.
    debugPrint('Store SDK call "$label" failed: $e');
    showToast('Add keys in Settings to run live${reason(e)}');
  }
}

/// The department picked on the Core screen's Department row, or null when
/// none is picked. With null, SalesIQ routes the chat by itself.
String? storeDepartment(BuildContext context) =>
    AppScope.of(context).department.value;

/// Starts a store chat with [question]. [customChatId] links the chat to a
/// product, an order, or the cart, and [department] routes it.
///
/// If the chat cannot start, it shows why and opens SalesIQ instead: the chat
/// that is linked to [customChatId] when there is one, otherwise the default
/// SalesIQ UI.
Future<void> startStoreChat(String question,
    {String? customChatId, String? department}) async {
  try {
    // Start a chat with a pre-filled first message.
    await ZohoSalesIQ.chat.start(question, customChatId, department);
    showToast('Opening chat…', ToastTone.success);
  } catch (e) {
    debugPrint('Store chat failed: $e');
    showToast(
        'Failed to start chat${reason(e)}. Opening SalesIQ…', ToastTone.danger);
    try {
      // Open the chat that is linked to the custom chat ID, or the default
      // SalesIQ UI when there is no custom chat ID.
      await ZohoSalesIQ.present(
        screen: customChatId == null
            ? null
            : SIQConversationScreen.withId(customChatId,
                sessionType: SIQSessionType.chat),
      );
    } catch (presentError) {
      debugPrint('Store present failed: $presentError');
      showToast(
          'Could not open SalesIQ${reason(presentError)}', ToastTone.danger);
    }
  }
}

/// A page of the Zylker store. Push store pages with this route, so that
/// [StoreLauncherObserver] knows the visitor is still in the store.
class StoreRoute<T> extends MaterialPageRoute<T> {
  /// Creates a store page route that builds its page with [builder].
  StoreRoute({required super.builder, super.settings});
}

/// Hides the SalesIQ launcher while a Zylker store page is shown, because the
/// store has its own chat button.
///
/// The launcher is hidden once when the visitor enters the store, and shown
/// again once when the visitor leaves it for any other screen, with the
/// visibility that the Launcher screen last applied
/// ([AppState.launcherVisibility]), or [VisibilityMode.always] if it never
/// applied one. Moving between store pages does not change it.
class StoreLauncherObserver extends NavigatorObserver {
  /// Creates the observer. It reads the last applied launcher visibility from
  /// [app].
  StoreLauncherObserver(this._app);

  final AppState _app;
  bool _isLauncherHidden = false;

  /// Whether the launcher is hidden because a store page is shown.
  bool get isLauncherHidden => _isLauncherHidden;

  void _onPageShown(Route<dynamic>? route) {
    // Dialogs and sheets open over a page, so only full pages count.
    if (route is! PageRoute) return;
    final isStorePage =
        route is StoreRoute || route.settings.name == Routes.store;
    if (isStorePage && !_isLauncherHidden) {
      _isLauncherHidden = true;
      // Hide the launcher on every store page.
      ZohoSalesIQ.launcher.show(VisibilityMode.never);
    } else if (!isStorePage && _isLauncherHidden) {
      _isLauncherHidden = false;
      final last = _app.launcherVisibility;
      if (last != null && last.isCustom) {
        // Show the custom launcher again with its last applied visibility.
        ZohoSalesIQ.launcher.setVisibilityModeToCustomLauncher(last.mode);
      } else {
        // Show the launcher again with its last applied visibility.
        ZohoSalesIQ.launcher.show(last?.mode ?? VisibilityMode.always);
      }
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _onPageShown(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _onPageShown(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // The page underneath is shown again.
    _onPageShown(previousRoute);
  }
}
