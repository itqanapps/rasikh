import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';

/// The color of a task track.
Color trackColor(AppColors colors, Track track) => switch (track) {
  Track.newMemorization => colors.trackNew,
  Track.near => colors.trackNear,
  Track.far => colors.trackFar,
};

/// A small round mark in a track's color: filled, or outlined for planned
/// (not yet done) work.
class TrackDot extends StatelessWidget {
  const TrackDot(this.track, {super.key, this.size = 6, this.filled = true});

  final Track track;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = trackColor(context.colors, track);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : null,
        border: filled ? null : Border.all(color: color, width: 1.5),
      ),
    );
  }
}
