import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/app/features/spills/views/new_spills.dart';
import 'package:ask_jimmy/app/features/spills/views/spills.dart';
import 'package:ask_jimmy/app/features/activity/views/activity.dart';
import 'package:ask_jimmy/app/features/profile/views/profile.dart';
import 'package:ask_jimmy/app/features/status/views/status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:lite_router/lite_router.dart';

class Home extends ConsumerStatefulWidget {
  final UserModel user;
  const Home({super.key, required this.user});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  int currentIndex = 0;

  List<Widget> _items() {
    final u = widget.user;
    return [
      Spills(),
      Status(),
      NewSpills(user: u),
      Activity(),
      Profile(user: u),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final indicatorAlignment = Alignment(
      -1.0 + (currentIndex * (2.0 / (_items().length - 1))),
      0.0,
    );

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: _items()),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
          child: Container(
            height: 68,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  alignment: indicatorAlignment,
                  child: FractionallySizedBox(
                    widthFactor: 1 / _items().length,
                    heightFactor: 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ),

                Row(
                  children: [
                    _navItem(
                      index: 0,
                      icon: HugeIconsStroke.messageQuestion,
                      selectedIcon: HugeIconsSolid.messageQuestion,
                      colors: colors,
                    ),
                    _navItem(
                      index: 1,
                      icon: HugeIconsStroke.userStory,
                      selectedIcon: HugeIconsSolid.userStory,
                      colors: colors,
                    ),
                    _navItem(
                      index: 2,
                      icon: HugeIconsStroke.add01,
                      selectedIcon: HugeIconsSolid.add01,
                      colors: colors,
                    ),
                    _navItem(
                      index: 3,
                      icon: HugeIconsStroke.notification01,
                      selectedIcon: HugeIconsSolid.notification01,
                      colors: colors,
                    ),
                    _navItem(
                      index: 4,
                      icon: HugeIconsStroke.user,
                      selectedIcon: HugeIconsSolid.user03,
                      colors: colors,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required dynamic icon,
    required dynamic selectedIcon,
    required ColorScheme colors,
  }) {
    final selected = currentIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (index == 2) {
            context.push(
              NewSpills(user: widget.user),
              transition: LiteTransition.slideUp,
            );
            return;
          }
          if (currentIndex != index) {
            setState(() => currentIndex = index);
          }
        },
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: Icon(
              selected ? selectedIcon : icon,
              key: ValueKey('${index}_$selected'),
              size: 30,
              fontWeight: .bold,

              color: selected ? colors.onSurface : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
