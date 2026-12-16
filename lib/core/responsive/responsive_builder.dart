import 'package:flutter/material.dart';
import 'breakpoints.dart';

/// Builds different widget trees depending on the current [ScreenSize].
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Breakpoints.fromWidth(constraints.maxWidth);
        return switch (size) {
          ScreenSize.desktop => desktop(context),
          ScreenSize.tablet => (tablet ?? desktop)(context),
          ScreenSize.mobile => mobile(context),
        };
      },
    );
  }
}

/// Centers content on wide screens with a comfortable maximum width.
class CenteredContentContainer extends StatelessWidget {
  const CenteredContentContainer({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContentWidth,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
