import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/spill_provider.dart';
import 'package:ask_jimmy/app/features/spills/views/spill_card.dart';
import 'package:ask_jimmy/shared/ui/avatars.dart';
import 'package:ask_jimmy/shared/ui/extras.dart';
import 'package:ask_jimmy/shared/ui/ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lite_router/lite_router.dart';

class NewSpills extends ConsumerStatefulWidget {
  final UserModel user;
  const NewSpills({super.key, required this.user});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AddSpillsState();
}

class _AddSpillsState extends ConsumerState<NewSpills> {
  final contentController = TextEditingController();
  bool isLoading = false;
  String get id => ref.watch(uuidProvider).v8();

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = colors.onSurface.withValues(alpha: 0.8);

    return Scaffold(
      appBar: AppBar(
        leading: appBackButtonX(),
        title: Text("New Spill", style: TextStyle(fontWeight: .bold)),
      ),
      body: Column(
        children: [
          Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Column(
                  children: [
                    spillCardTop(
                      SpillModel(
                        id: id,
                        uid: "uid",
                        content: "content",
                        username: widget.user.name,
                        avatar: widget.user.avatar,
                        parentId: null,
                        isTrashed: false,
                        createdAt: Timestamp.now(),
                        updatedAt: Timestamp.now(),
                        likes: [],
                        replies: [],
                        favorites: [],
                      ),
                      iconColor,
                    ),
                    TextFormField(
                      maxLines: null,
                      minLines: null,
                      controller: contentController,
                      autofocus: true,
                      style: const TextStyle(
                        fontSize: 16.5,
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.05,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,

                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'Spill something',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: .end,
              children: [
                CupertinoButton(
                  onPressed: () async {
                    try {
                      if (contentController.text.trim().isEmpty) {
                        UI.overlay.show(
                          title: "Your spill can't be empty",
                          type: .warning,
                        );
                        return;
                      }
                      setState(() {
                        isLoading = true;
                      });
                      final spill = SpillModel(
                        id: id,
                        uid: widget.user.uid,
                        username: widget.user.name,
                        avatar: widget.user.avatar,
                        content: contentController.text.trim(),
                        parentId: null,
                        likes: [],
                        replies: [],
                        favorites: [],
                        isTrashed: false,
                        createdAt: Timestamp.now(),
                        updatedAt: Timestamp.now(),
                      );

                      final res = await ref
                          .watch(spillServiceProvider)
                          .createSpill(spill);
                      if (res == .success) {
                        UI.overlay.show(title: "Posted", type: .success);
                        if (context.mounted) {
                          context.back();
                        }
                      } else {
                        UI.overlay.show(
                          title: "Something went wrong, please try again.",
                          type: .error,
                        );
                      }
                    } catch (err) {
                      UI.overlay.show(title: err.toString(), type: .error);
                    } finally {
                      if (context.mounted) {
                        setState(() {
                          isLoading = false;
                        });
                      }
                    }
                  },
                  padding: .zero,
                  child: IntrinsicWidth(
                    child: UI.button.button(
                      child: isLoading
                          ? UI.loader.loader(color: Colors.white)
                          : Text("Post"),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
