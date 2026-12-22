import 'package:rasikh/features/widgets/widget_bridge.dart';

/// Records snapshots saved for the home-screen widget.
class FakeHomeWidget implements HomeWidgetBridge {
  FakeHomeWidget({this.dynamicColors = true});

  bool dynamicColors;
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

  @override
  Future<bool> supportsDynamicColors() async => dynamicColors;
}
