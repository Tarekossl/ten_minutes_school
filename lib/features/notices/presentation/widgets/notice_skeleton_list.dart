import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme_context.dart';

/// Placeholder rows shown while notices load, with a gentle pulse.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key, this.rows = 6});

  final int rows;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final color = context.palette.skeleton;
    final tile = s.xxl + s.lg;

    Widget bar(double widthFactor) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: s.md,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(s.radiusSm),
        ),
      ),
    );

    return Semantics(
      liveRegion: true,
      // The screen reader hears "Notices" once, not every placeholder.
      excludeSemantics: true,
      child: FadeTransition(
        opacity: _pulse,
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(s.lg),
          itemCount: widget.rows,
          separatorBuilder: (_, _) => SizedBox(height: s.lg),
          itemBuilder: (_, _) => Row(
            children: [
              Container(
                width: tile,
                height: tile,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(s.radiusMd),
                ),
              ),
              SizedBox(width: s.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(1),
                    SizedBox(height: s.sm),
                    bar(0.55),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
