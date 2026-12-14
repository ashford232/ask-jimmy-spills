import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/app/auth/logic/user_provider.dart';
import 'package:ask_jimmy/app/auth/views/auth_error_view.dart';

import 'package:ask_jimmy/app/features/spills/logic/spill_provider.dart';
import 'package:ask_jimmy/app/features/spills/views/spill_card.dart';
import 'package:ask_jimmy/shared/ui/avatars.dart';
import 'package:ask_jimmy/shared/ui/extras.dart';
import 'package:ask_jimmy/shared/ui/ui.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';

class Profile extends ConsumerStatefulWidget {
  final UserModel user;
  const Profile({super.key, required this.user});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<Profile> {
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(getUserProvider(null));
    final colors = Theme.of(context).colorScheme;
    final userSpills = ref.watch(getUserSpills(widget.user.uid));
    final userReplies = ref.watch(getUserSpillsReplies(widget.user.uid));

    return Scaffold(
      appBar: AppBar(
        leading: appIconButton(
          onPressed: () {},
          icon: HugeIconsStroke.analytics02,
        ),
        actions: [
          appIconButton(onPressed: () {}, icon: HugeIconsStroke.share08),
          const SizedBox(width: 12),
          appIconButton(onPressed: () {}, icon: HugeIconsStroke.settings01),
          const SizedBox(width: 12),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: userAsync.when(
        skipLoadingOnRefresh: true,
        data: (user) {
          if (user == null) {
            return AuthErrorView(
              err: "Authentication Error",
              st: StackTrace.fromString("No user found"),
            );
          }

          return DefaultTabController(
            length: 2,
            child: RefreshIndicator(
              notificationPredicate: (notification) => notification.depth == 2,
              onRefresh: () async {
                await Future.wait([
                  ref.refresh(getUserProvider(null).future),
                  ref.refresh(getUserSpills(widget.user.uid).future),
                  ref.refresh(getUserSpillsReplies(widget.user.uid).future),
                ]);
              },
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
                        child: _buildHeader(user),
                      ),
                    ),

                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _SliverTabBarDelegate(
                        backgroundColor: colors.surface,
                        tabBar: TabBar(
                          indicatorSize: TabBarIndicatorSize.label,
                          isScrollable: true,
                          tabAlignment: TabAlignment.start,
                          splashFactory: NoSplash.splashFactory,
                          indicator: UnderlineTabIndicator(
                            borderSide: BorderSide(
                              width: 1.3,
                              color: colors.onSurface,
                            ),
                          ),
                          labelColor: colors.onSurface,
                          unselectedLabelColor: colors.outline,
                          padding: EdgeInsets.zero,
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          tabs: const [
                            Tab(text: "Spills"),
                            Tab(text: "Replies"),
                          ],
                        ),
                      ),
                    ),
                  ];
                },
                // 3. Tab Views
                body: TabBarView(
                  children: [
                    // Spills Tab
                    userSpills.when(
                      skipLoadingOnRefresh: true,
                      data: (spillsResult) {
                        if (spillsResult.items.isEmpty) {
                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(
                                height: 300,
                                child: Center(child: Text('No spills yet')),
                              ),
                            ],
                          );
                        }

                        return ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemCount: spillsResult.items.length,
                          itemBuilder: (context, index) {
                            final spill = spillsResult.items[index];

                            return SpillCard(spillModel: spill, user: user);
                          },
                        );
                      },
                      error: (err, st) => AuthErrorView(err: err, st: st),
                      loading: () => Center(child: UI.loader.loader()),
                    ),

                    // Replies Tab
                    userReplies.when(
                      skipLoadingOnRefresh: true,
                      data: (repliesResult) {
                        if (repliesResult.items.isEmpty) {
                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(
                                height: 300,
                                child: Center(child: Text('No replies yet')),
                              ),
                            ],
                          );
                        }

                        return ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: repliesResult.items.length,
                          itemBuilder: (context, index) {
                            final reply = repliesResult.items[index];
                            return ListTile(title: Text(reply.content));
                          },
                        );
                      },
                      error: (err, st) => AuthErrorView(err: err, st: st),
                      loading: () => Center(child: UI.loader.loader()),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        error: (error, st) => AuthErrorView(err: error, st: st),
        loading: () => Center(child: UI.loader.loader()),
      ),
    );
  }

  Row _buildHeader(UserModel user) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        buildUserAvatar(user: user, height: 60, width: 60),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name.split(" ").length == 2
                    ? "${user.name.split(" ")[0]}\n${user.name.split(" ")[1]}"
                    : user.name,
                maxLines: 2,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;

  _SliverTabBarDelegate({required this.tabBar, required this.backgroundColor});

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) {
    return oldDelegate.tabBar != tabBar ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
