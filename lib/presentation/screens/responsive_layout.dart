import 'package:flutter/material.dart';
import 'package:instagram/core/utility/constant.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobileScreenLayout;
  final Widget webScreenLayout;
  const ResponsiveLayout({
    super.key,
    required this.mobileScreenLayout,
    required this.webScreenLayout,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor = Theme.of(context).scaffoldBackgroundColor;
    final Widget activeLayout =
        isThatMobile ? mobileScreenLayout : webScreenLayout;

    return ColoredBox(
      color: bgColor,
      child: activeLayout,
    );
  }
}import 'package:flutter/material.dart';
import 'package:instagram/core/utility/constant.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobileScreenLayout;
  final Widget webScreenLayout;
  const ResponsiveLayout({
    super.key,
    required this.mobileScreenLayout,
    required this.webScreenLayout,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor = Theme.of(context).scaffoldBackgroundColor;
    final Widget activeLayout =
        isThatMobile ? mobileScreenLayout : webScreenLayout;

    return ColoredBox(
      color: bgColor,
      child: activeLayout,
    );
  }
}
