import 'package:flutter/material.dart';

/// Responsive container that centers content on web with max width
/// and provides full width on mobile for a subtle, professional look
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsets? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 900,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 900;

    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isWeb ? maxWidth : double.infinity,
        ),
        padding: padding ?? EdgeInsets.symmetric(
          horizontal: isWeb ? 48 : 16,
          vertical: isWeb ? 32 : 16,
        ),
        child: child,
      ),
    );
  }
}

/// Responsive scaffold wrapper for consistent layout across all screens
class ResponsiveScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final double maxWidth;

  const ResponsiveScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.maxWidth = 900,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 900;

    return Scaffold(
      backgroundColor: isWeb ? const Color(0xFFF5F5F5) : Colors.white,
      appBar: appBar,
      body: isWeb
          ? Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                margin: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: body,
                ),
              ),
            )
          : body,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
