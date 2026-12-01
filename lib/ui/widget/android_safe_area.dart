import 'package:flutter/widgets.dart';
import 'package:pix_facil/core/util/util.dart';

/// Aplica [SafeArea] somente quando executando nativamente em Android.
class AndroidSafeArea extends StatelessWidget {
  const AndroidSafeArea({
    super.key,
    required this.child,
    this.left = true,
    this.top = true,
    this.right = true,
    this.bottom = true,
    this.minimum = EdgeInsets.zero,
  });

  final Widget child;
  final bool left;
  final bool top;
  final bool right;
  final bool bottom;
  final EdgeInsets minimum;

  @override
  Widget build(BuildContext context) {
    if (!Util.isAndroid) {
      return child;
    }
    return SafeArea(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      minimum: minimum,
      child: child,
    );
  }
}
