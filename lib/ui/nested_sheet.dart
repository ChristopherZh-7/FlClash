import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

const double _defaultModalWidth = 560;
const double _defaultModalHeight = 680;
const double _modalViewportMargin = 32;

/// Opened from a sheet, moves in as that sheet's next page, which the sheet
/// sizes itself to; elsewhere, pushes [page] as a page of its own.
Future<T?> pushNestedPage<T>(BuildContext context, Widget page) {
  if (isSheetPage(context)) {
    return Navigator.of(context).push(PagedSheetRoute<T>(builder: (_) => page));
  }
  return BaseNavigator.push<T>(context, page);
}

/// Opens a centered floating modal dialog on desktop (or a bottom sheet on
/// mobile) with a fixed stable height so switching tabs, filters, or states
/// never causes the dialog to jump.
Future<T?> showCenteredDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double maxWidth = _defaultModalWidth,
  double maxHeight = _defaultModalHeight,
  bool fixedHeight = true,
  bool wrapInNestedPages = false,
  Color? backgroundColor,
  List<double> detents = snapSheetDetents,
}) {
  if (context.isMobileView) {
    return showSheet<T>(
      context: context,
      props: SheetProps(
        backgroundColor:
            backgroundColor ?? nestedPagedSheetProps.backgroundColor,
        detents: detents,
      ),
      builder: wrapInNestedPages
          ? (_) => NestedPagedSheet(builder: builder)
          : builder,
    );
  }
  final navigator = sheetNavigatorOf(context);
  return navigator.push(
    _CenteredModalRoute<T>(
      builder: wrapInNestedPages
          ? (_) => NestedPagedSheet(builder: builder)
          : builder,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      fixedHeight: fixedHeight,
      backgroundColor: backgroundColor,
      barrierColor: context.colorScheme.modalScrim,
      barrierLabel: UiLocalizations.of(context).close,
    ),
  );
}

/// Opened from a sheet, moves in as that sheet's next page on every layout;
/// elsewhere, opens a centered floating modal on desktop (or bottom sheet on
/// mobile) that holds the pages opened from it.
Future<T?> showNestedSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  List<double> detents = snapSheetDetents,
  double maxWidth = _defaultModalWidth,
  double maxHeight = _defaultModalHeight,
}) {
  if (isSheetPage(context)) {
    return Navigator.of(context).push(PagedSheetRoute<T>(builder: builder));
  }
  return showCenteredDialog<T>(
    context,
    builder: builder,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
    fixedHeight: false,
    wrapInNestedPages: true,
    backgroundColor: nestedPagedSheetProps.backgroundColor,
    detents: detents,
  );
}

Future<T?> showNestedExtend<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  ExtendProps props = const ExtendProps(),
  double maxWidth = _defaultModalWidth,
  double maxHeight = _defaultModalHeight,
}) {
  if (isSheetPage(context)) {
    return Navigator.of(context).push(PagedSheetRoute<T>(builder: builder));
  }
  if (context.isMobileView || props.forceFull) {
    return showExtend<T>(context, props: props, builder: builder);
  }
  return showCenteredDialog<T>(
    context,
    builder: builder,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
    fixedHeight: false,
    wrapInNestedPages: true,
    backgroundColor: nestedPagedSheetProps.backgroundColor,
  );
}

class _CenteredModalRoute<T> extends PopupRoute<T>
    with SheetCoverRouteMixin<T>, AlertMotionRouteMixin<T>, AlertHostRoute<T> {
  _CenteredModalRoute({
    required this.builder,
    required this.maxWidth,
    required this.maxHeight,
    required this.fixedHeight,
    required this.barrierColor,
    required this.barrierLabel,
    this.backgroundColor,
  });

  final WidgetBuilder builder;
  final double maxWidth;
  final double maxHeight;
  final bool fixedHeight;
  final Color? backgroundColor;

  @override
  final Color barrierColor;

  @override
  final String barrierLabel;

  @override
  bool get barrierDismissible => true;

  final _dismissHandler = ValueNotifier<SheetDismissHandler?>(null);

  @override
  VoidCallback get onBarrierDismiss =>
      () => unawaited(_dismiss());

  Future<void> _dismiss() async {
    final handler = _dismissHandler.value;
    if (handler != null) {
      await handler();
    } else {
      await navigator?.maybePop();
    }
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return ElevatedSurfaceTheme(
      child: _CenteredModalFrame(
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        fixedHeight: fixedHeight,
        backgroundColor: backgroundColor,
        dismissHandler: _dismissHandler,
        builder: builder,
      ),
    );
  }

  @override
  void dispose() {
    _dismissHandler.dispose();
    super.dispose();
  }
}

/// Marks a desktop centered modal card so embedded [Scaffold] pages render
/// non-overlapping fixed header/footer bars with clipped internal scrolling
/// and top-bar search instead of mobile floating overlays.
class CenteredModalScope extends InheritedWidget {
  const CenteredModalScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CenteredModalScope>() != null;

  @override
  bool updateShouldNotify(CenteredModalScope oldWidget) => false;
}

class _CenteredModalFrame extends StatelessWidget {
  const _CenteredModalFrame({
    required this.maxWidth,
    required this.maxHeight,
    required this.fixedHeight,
    required this.backgroundColor,
    required this.dismissHandler,
    required this.builder,
  });

  final double maxWidth;
  final double maxHeight;
  final bool fixedHeight;
  final Color? backgroundColor;
  final ValueNotifier<SheetDismissHandler?> dismissHandler;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(
            _modalViewportMargin,
          ).copyWith(bottom: _modalViewportMargin + keyboard),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = math.min(maxWidth, constraints.maxWidth);
              final height = math.min(maxHeight, constraints.maxHeight);
              return Center(
                child: SizedBox(
                  width: width,
                  height: fixedHeight ? height : null,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: height),
                    child: Surface(
                      color:
                          backgroundColor ??
                          SurfaceLevel.page.colorOf(theme.colorScheme),
                      shape: formSheetShape,
                      clipBehavior: Clip.antiAlias,
                      child: Builder(
                        builder: (context) => MediaQuery.removeViewInsets(
                          context: context,
                          removeBottom: true,
                          child: CenteredModalScope(
                            child: SheetProvider(
                              type: SheetType.formSheet,
                              child: SheetDismissScope(
                                handler: dismissHandler,
                                child: Builder(builder: builder),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
