import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/app/auth/logic/user_provider.dart';
import 'package:ask_jimmy/app/auth/views/auth_error_view.dart';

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
  bool isFetchingReplies = false;
  bool isFetchingSpills = false;
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(getUserProvider(null));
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
                await Future.wait([ref.refresh(getUserProvider(null).future)]);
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
                  ];
                },
                body: Column(children: []),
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
