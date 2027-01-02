import 'package:flutter/material.dart';

/// Requests tab changes and one-shot snackbars on [DashboardShell].
class DashboardNavigation extends ChangeNotifier {
  int? _requestedTabIndex;
  String? _snackBarMessage;

  void openSitesTab({String? snackBarMessage}) {
    _requestedTabIndex = 1;
    _snackBarMessage = snackBarMessage;
    notifyListeners();
  }

  (int? tabIndex, String? message) consumeRequest() {
    final tab = _requestedTabIndex;
    final message = _snackBarMessage;
    _requestedTabIndex = null;
    _snackBarMessage = null;
    return (tab, message);
  }
}

class DashboardNavigationScope extends InheritedWidget {
  const DashboardNavigationScope({
    super.key,
    required this.navigation,
    required super.child,
  });

  final DashboardNavigation navigation;

  static DashboardNavigation of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<DashboardNavigationScope>();
    assert(scope != null, 'DashboardNavigationScope not found');
    return scope!.navigation;
  }

  @override
  bool updateShouldNotify(covariant DashboardNavigationScope oldWidget) =>
      navigation != oldWidget.navigation;
}