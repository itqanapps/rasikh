import 'package:rasikh/features/widgets/widget_bridge.dart';

/// Records snapshots saved for the home-screen widget.
class FakeHomeWidget implements HomeWidgetBridge {
  final saved = <String>[];
  WidgetLaunch? launch;

  @override
  Future<void> save(String snapshot) async => saved.add(snapshot);

  @override
  Future<WidgetLaunch?> takeLaunch() async {
    final l = launch;
    launch = null;
    return l;
  }
}
