import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/spill_provider.dart';
import 'package:ask_jimmy/app/features/spills/views/spill_view.dart';
import 'package:ask_jimmy/shared/ui/avatars.dart';
import 'package:ask_jimmy/shared/ui/extras.dart';
import 'package:ask_jimmy/shared/ui/ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:lite_router/lite_router.dart';
import 'package:timeago/timeago.dart' as timeago;

class SpillCard extends StatefulWidget {
  const SpillCard({
    super.key,
    required this.spillModel,
    required this.user,
    this.isInnerView,
  });
  final UserModel user;
  final SpillModel spillModel;
  final bool? isInnerView;

  @override
  State<SpillCard> createState() => _SpillCardState();
}

class _SpillCardState extends State<SpillCard> {
  late SpillModel spill;
  @override
  void initState() {
    super.initState();

    spill = widget.spillModel;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = colors.onSurface.withValues(alpha: 0.8);

    return GestureDetector(
      behavior: .opaque,
      onTap: () {
        if (widget.isInnerView == true) {
          return;
        }
        context.push(
          SpillView(
            user: widget.user,
            spillModel: spill,
            onClose: (newSpill) {
              spill = newSpill;
              setState(() {});
            },
          ),
        );
      },
      child: Container(
        key: ValueKey(spill.id),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            spillCardTop(spill, iconColor),
            const SizedBox(height: 5),

            Text(
              spill.content,
              style: const TextStyle(
                fontSize: 16.5,
                height: 1.4,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.05,
              ),
            ),
            const SizedBox(height: 5),
            BuildSpillAction(
              uid: widget.user.uid,
              spill: spill,
              onChange: (newSpill) {
                spill = newSpill;
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }
}

class BuildSpillAction extends ConsumerStatefulWidget {
  final String uid;
  final SpillModel spill;
  final void Function(SpillModel) onChange;
  const BuildSpillAction({
    super.key,
    required this.spill,
    required this.uid,
    required this.onChange,
  });

  @override
  ConsumerState<BuildSpillAction> createState() => _BuildSpillActionState();
}

class _BuildSpillActionState extends ConsumerState<BuildSpillAction> {
  late List<String> likes;

  late List<String> replies;

  late List<String> favorites;

  @override
  void initState() {
    super.initState();
    likes = widget.spill.likes;
    replies = widget.spill.replies;
    favorites = widget.spill.favorites;
  }

  void toggleLike() {}

  void onChange() {
    widget.onChange(
      widget.spill.copyWith(
        likes: likes,
        favorites: favorites,
        replies: replies,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = colors.onSurface.withValues(alpha: 0.8);
    bool hasLiked = likes.contains(widget.uid);
    bool hasReplied = replies.contains(widget.uid);
    bool hasFavorited = favorites.contains(widget.uid);
    final spillService = ref.watch(spillServiceProvider);
    final iconSize = 25.0;
    return Transform.translate(
      offset: Offset(0, 0),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Row(
            crossAxisAlignment: .start,
            children: [
              // like
              Row(
                children: [
                  appIconButton(
                    onPressed: () async {
                      try {
                        if (hasLiked) {
                          likes.removeWhere((val) => val == widget.uid);
                        } else {
                          likes.add(widget.uid);
                        }
                        onChange();
                        setState(() {});
                        await spillService.toggleLike(spill: widget.spill);
                      } catch (err) {
                        debugPrint(err.toString());
                      }
                    },
                    icon: hasLiked
                        ? HugeIconsSolid.thumbsUp
                        : HugeIconsStroke.thumbsUp,
                    color: hasLiked ? colors.primary : iconColor,
                    size: iconSize,
                  ),
                  animatedCount(
                    likes.length,
                    color: hasLiked ? colors.primary : null,
                  ),
                ],
              ),

              const SizedBox(width: 15),
              // reply
              Row(
                children: [
                  appIconButton(
                    onPressed: () {
                      try {} catch (err) {
                        debugPrint(err.toString());
                      }
                    },
                    color: iconColor,
                    icon: hasReplied
                        ? HugeIconsSolid.comment03
                        : HugeIconsStroke.comment03,
                    size: iconSize,
                  ),
                  animatedCount(replies.length),
                ],
              ),

              const SizedBox(width: 15),
              appIconButton(
                onPressed: () {},
                icon: HugeIconsStroke.share08,
                color: iconColor,
                size: iconSize,
              ),
            ],
          ),

          Row(
            children: [
              // favorite
              appIconButton(
                onPressed: () async {
                  try {
                    if (hasFavorited) {
                      favorites.removeWhere((val) => val == widget.uid);
                      UI.overlay.show(title: "Unsaved");
                    } else {
                      favorites.add(widget.uid);
                      UI.overlay.show(title: "Saved");
                    }
                    onChange();
                    setState(() {});
                    await spillService.toggleFavorite(spill: widget.spill);
                  } catch (err) {
                    debugPrint(err.toString());
                  }
                },
                color: iconColor,
                icon: hasFavorited
                    ? HugeIconsSolid.bookmark01
                    : HugeIconsStroke.bookmarkAdd01,
                size: iconSize,
              ),

              animatedCount(favorites.length),
            ],
          ),
        ],
      ),
    );
  }
}

Widget animatedCount(int count, {Color? color}) {
  return AnimatedSwitcher(
    duration: const Duration(milliseconds: 250),
    transitionBuilder: (child, animation) {
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.7),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

      return ClipRect(
        child: FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        ),
      );
    },
    child: count > 0
        ? Text(
            "$count",
            key: ValueKey(count),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          )
        : const SizedBox.shrink(key: ValueKey('empty')),
  );
}

UserModel getUserFromSpill(SpillModel spill) {
  return UserModel(
    uid: spill.uid,
    name: spill.username,
    email: "",
    phone: "",
    avatar: spill.avatar,
    createdAt: Timestamp.now().toDate(),
    updatedAt: Timestamp.now().toDate(),
  );
}

Row spillCardTop(SpillModel spill, Color iconColor) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      buildUserAvatar(user: getUserFromSpill(spill), width: 30, height: 30),
      const SizedBox(width: 8),
      Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  spill.username,
                  maxLines: 1,

                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    height: 1,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                Text(
                  timeago.format(spill.createdAt.toDate(), locale: 'en_short'),
                  style: TextStyle(
                    height: 1,
                    fontWeight: .bold,
                    fontSize: 13,
                    color: iconColor,
                  ),
                ),
              ],
            ),
            appIconButton(
              onPressed: () {},
              color: iconColor,
              icon: HugeIconsStroke.moreHorizontal,
            ),
          ],
        ),
      ),
    ],
  );
}
