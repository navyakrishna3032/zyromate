import 'package:flutter/material.dart';
import 'package:zyromate/core/constants/app_constants.dart';


class ResponsiveInfo {
  final Size screenSize;
  final Orientation orientation;
  final bool isMobile;
  final bool isTablet;
  final bool isDesktop;
  final EdgeInsetsGeometry pagePadding;
  final double maxWidth;
  final double scaleFactor;

  ResponsiveInfo._({
    required this.screenSize,
    required this.orientation,
    required this.isMobile,
    required this.isTablet,
    required this.isDesktop,
    required this.pagePadding,
    required this.maxWidth,
    required this.scaleFactor,
  });

  factory ResponsiveInfo.of(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1024;
    final isDesktop = width >= 1024;

    final horizontalPadding = isDesktop
        ? AppDimensions.paddingXL
        : isTablet
        ? AppDimensions.paddingL
        : AppDimensions.paddingM;
    final double maxWidth = isDesktop
        ? 1100.0
        : isTablet
        ? 860.0
        : double.infinity;
    final double scaleFactor = (width / 390).clamp(0.85, 1.15);

    return ResponsiveInfo._(
      screenSize: size,
      orientation: MediaQuery.of(context).orientation,
      isMobile: isMobile,
      isTablet: isTablet,
      isDesktop: isDesktop,
      pagePadding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppDimensions.paddingM,
      ),
      maxWidth: maxWidth,
      scaleFactor: scaleFactor,
    );
  }

  double scale(double value) {
    return (value * scaleFactor).clamp(value * 0.85, value * 1.15);
  }

  double widthPct(double percent) => screenSize.width * percent;
  double heightPct(double percent) => screenSize.height * percent;
}

class ResponsiveScreen extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final double? maxWidth;

  const ResponsiveScreen({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.backgroundColor,
    this.padding,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final info = ResponsiveInfo.of(context);

    return Scaffold(
      backgroundColor:
          backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      appBar: appBar,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth ?? info.maxWidth),
            child: Padding(padding: padding ?? info.pagePadding, child: body),
          ),
        ),
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
