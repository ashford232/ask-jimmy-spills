import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_model.dart';
import 'package:ask_jimmy/app/features/spills/views/spill_card.dart';
import 'package:ask_jimmy/shared/ui/extras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:lite_router/lite_router.dart';

class SpillView extends ConsumerStatefulWidget {
  final UserModel user;
  final SpillModel spillModel;
  final void Function(SpillModel) onClose;
  const SpillView({
    super.key,
    required this.user,
    required this.spillModel,
    required this.onClose,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SpillViewState();
}

class _SpillViewState extends ConsumerState<SpillView> {
  final ScrollController _controller = ScrollController();

  bool _isScrolled = false;
  late SpillModel newSpill;
  @override
  void initState() {
    super.initState();

    _controller.addListener(() {
      final shouldChange = _controller.offset > 200;

      if (shouldChange != _isScrolled) {
        setState(() => _isScrolled = shouldChange);
      }
    });

    newSpill = widget.spillModel;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleOnClose() {
    widget.onClose(newSpill);
  }

  @override
  Widget build(BuildContext context) {
    final spill = widget.spillModel;
    final colors = Theme.of(context).colorScheme;
    final iconColor = colors.onSurface.withValues(alpha: 0.8);
    final user = widget.user;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        _handleOnClose();
        context.back();
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          leading: appBackButton(
            onPressed: () {
              _handleOnClose();
            },
          ),
          title: _isScrolled ? spillCardTop(spill, iconColor) : Text("Spill"),
          actions: [
            appIconButton(onPressed: () {}, icon: HugeIconsStroke.share08),
            const SizedBox(width: 12),

            appIconButton(
              onPressed: () {},
              icon: HugeIconsStroke.moreHorizontalCircle02,
            ),
            const SizedBox(width: 12),

            if (_isScrolled)
              appIconButton(onPressed: () {}, icon: HugeIconsStroke.arrowUp02),
            const SizedBox(width: 12),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Column(
                      crossAxisAlignment: .start,
                      children: [
                        SpillCard(
                          spillModel: newSpill,
                          user: user,
                          isInnerView: true,
                        ),
                      ],
                    ),
                    Divider(height: 1),
                  ],
                ),
              ),
            ),
            
          ],
        ),
      ),
    );
  }
}
