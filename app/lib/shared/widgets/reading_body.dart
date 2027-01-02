import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'deck_header.dart';

/// Pins actions while keeping long titles and content free to wrap and scroll.
class ReadingBody extends StatelessWidget {
  const ReadingBody({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.intro,
    this.leading,
    this.deck = false,
    this.deckStatus,
    this.titleAction,
  });

  final String title;
  final Widget child;
  final Widget? intro;

  /// A small mark before the title, such as the app logo.
  final Widget? leading;
  final bool deck;
  final Widget? deckStatus;
  final Widget? titleAction;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final back = ModalRoute.canPopOf(context) ?? false;
    final titleStyle = back
        ? theme.textTheme.titleLarge
        : theme.textTheme.headlineSmall;
    final label = Semantics(
      header: true,
      child: Text(title, style: titleStyle),
    );
    final heading = leading == null
        ? label
        : Row(
            children: [
              leading!,
              const SizedBox(width: AppSpacing.small),
              Flexible(child: label),
            ],
          );
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, bounds) {
          final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
          // Four actions leave too little room for the title on most phones.
          final roomNeeded = actions.length > 3 ? 440 : 360;
          final separateTitle = deck
              ? deckStatus == null
              : bounds.maxWidth < roomNeeded * scale || title.length > 22;
          final split =
              intro != null &&
              bounds.maxWidth >= AppSpacing.medium &&
              bounds.maxHeight >= 480 &&
              scale <= 1.3;
          final actionWidth =
              bounds.maxWidth -
              2 * AppSpacing.screen -
              (back ? AppSpacing.touchTarget : 0);
          final width = split && bounds.maxWidth >= AppSpacing.expanded
              ? AppSpacing.wideContent
              : AppSpacing.readingWidth;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: CustomScrollView(
                slivers: [
                  PinnedHeaderSliver(
                    child: deck
                        ? DeckHeader(status: deckStatus)
                        : ColoredBox(
                            color: theme.scaffoldBackgroundColor,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.screen,
                                vertical: AppSpacing.small,
                              ),
                              child: Row(
                                children: [
                                  if (back) const BackButton(),
                                  Expanded(
                                    child: separateTitle
                                        ? const SizedBox.shrink()
                                        : heading,
                                  ),
                                  if (actions.isNotEmpty)
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: actionWidth > 0
                                            ? actionWidth
                                            : 0,
                                      ),
                                      child: Wrap(
                                        alignment: WrapAlignment.end,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: AppSpacing.small,
                                        children: actions,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (separateTitle) ...[
                            if (titleAction == null)
                              heading
                            else
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [heading, titleAction!],
                              ),
                            SizedBox(
                              height: titleAction == null
                                  ? AppSpacing.section
                                  : 4,
                            ),
                          ],
                          if (split)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 2, child: intro!),
                                const SizedBox(width: AppSpacing.screen),
                                Expanded(flex: 3, child: child),
                              ],
                            )
                          else ...[
                            if (intro != null) ...[
                              intro!,
                              const SizedBox(height: AppSpacing.section),
                            ],
                            child,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
