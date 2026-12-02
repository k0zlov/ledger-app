import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/controls/ledger_controls.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/finance/ledger_finance_rows.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/management/ledger_record_actions.dart';
import 'package:ledger/core/ui_kit/management/ledger_record_form.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:ledger/features/categories/view/categories_cubit.dart';
import 'package:ledger/features/categories/view/categories_state.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    required this.onBack,
    required this.onAdd,
    required this.onEdit,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<CategoryType> onAdd;
  final ValueChanged<int> onEdit;

  Future<void> _setArchived(
    BuildContext context,
    Category category, {
    required bool archived,
  }) async {
    final cubit = context.read<CategoriesCubit>();
    final id = category.id;
    if (id == null || cubit.state.mutatingId != null) return;
    if (archived) {
      final confirmed = await confirmRecordArchive(
        context,
        title: context.l10n.archiveCategoryQuestion,
        name: category.name,
        explanation:
            context.l10n.existingTransactionsAndBudgetsWillKeepThisCategory,
      );
      if (!confirmed || !context.mounted) return;
    }
    final failure = await cubit.setArchived(id, archived: archived);
    if (failure == null || !context.mounted) return;
    await showRecordActionError(
      context,
      title: archived
          ? context.l10n.couldNotArchiveCategory
          : context.l10n.couldNotRestoreCategory,
      description: context.failureMessage(failure),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final desktop = recordFormIsDesktop(context);
    final cubit = context.read<CategoriesCubit>();
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        final active = state.active.toList();
        final archived = state.archived.toList();
        return Scaffold(
          backgroundColor: theme.colors.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: LedgerScrollPage(
                  onRefresh: cubit.refresh,
                  refreshLabel: state.loading && state.hasLoaded
                      ? context.l10n.refreshingCategories
                      : null,
                  padding: EdgeInsets.symmetric(
                    horizontal: desktop
                        ? theme.spacing.xLarge
                        : theme.layout.mobilePagePadding,
                    vertical: theme.spacing.small,
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: theme.spacing.medium,
                        children: [
                          LedgerPageHeader(
                            title: context.l10n.categories,
                            compact: !desktop,
                            onBack: onBack,
                            action: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: desktop
                                  ? LedgerButton(
                                      label: context.l10n.addCategory,
                                      leadingIcon: LedgerIcons.add,
                                      onPressed: () => onAdd(state.type),
                                    )
                                  : LedgerIconButton(
                                      icon: LedgerIcons.add,
                                      tooltip: context.l10n.addCategory,
                                      onPressed: () => onAdd(state.type),
                                    ),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: LedgerSegmentedControl<CategoryType>(
                              choices: [
                                (
                                  value: CategoryType.expense,
                                  label: context.l10n.expense,
                                ),
                                (
                                  value: CategoryType.income,
                                  label: context.l10n.income,
                                ),
                              ],
                              value: state.type,
                              onChanged: cubit.selectType,
                            ),
                          ),
                          if (state.failure case final failure?)
                            LedgerErrorState(
                              title: context.l10n.couldNotLoadCategories,
                              description: context.failureMessage(
                                failure,
                              ),
                              retryLabel: context.l10n.tryAgain,
                              onRetry: () => unawaited(cubit.refresh()),
                            ),
                          if (state.loading && !state.hasLoaded)
                            LedgerLoadingState(
                              label: context.l10n.loadingCategories,
                            ),
                        ],
                      ),
                    ),
                    if (state.categories.isNotEmpty ||
                        (state.hasLoaded && state.failure == null)) ...[
                      _section(
                        context,
                        active,
                        state,
                        title: context.l10n.activeCategories,
                        empty: context.l10n.noActiveCategories,
                        desktop: desktop,
                      ),
                      _section(
                        context,
                        archived,
                        state,
                        title: context.l10n.archivedCategories,
                        empty: context.l10n.noArchivedCategories,
                        desktop: desktop,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _section(
    BuildContext context,
    List<Category> categories,
    CategoriesState state, {
    required String title,
    required String empty,
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    return SliverPadding(
      padding: EdgeInsets.only(top: theme.spacing.medium),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: theme.spacing.xSmall),
              child: LedgerManagementHeading(title: title, desktop: desktop),
            ),
          ),
          DecoratedSliver(
            decoration: BoxDecoration(
              color: theme.colors.cardBackground,
              borderRadius: BorderRadius.circular(theme.radius.card),
              border: Border.all(color: theme.colors.cardBorder),
            ),
            sliver: SliverPadding(
              padding: EdgeInsets.all(theme.spacing.xSmall),
              sliver: categories.isEmpty
                  ? SliverToBoxAdapter(
                      child: LedgerEmptyState(
                        title: empty,
                        icon: LedgerIcons.category,
                      ),
                    )
                  : SliverList.builder(
                      itemCount: categories.length,
                      itemBuilder: (context, index) =>
                          _row(context, categories[index], state),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, Category category, CategoriesState state) {
    final id = category.id;
    return LedgerCategoryRow(
      label: category.name,
      icon: LedgerIcons.forId(category.icon),
      iconColor: ledgerRecordColor(category.color),
      actions: id == null
          ? null
          : LedgerRecordMenu(
              tooltip: context.l10n.recordActions(category.name),
              enabled: state.mutatingId == null,
              items: [
                if (category.isArchived)
                  LedgerMenuItem(
                    label: context.l10n.restoreCategory,
                    onPressed: () => unawaited(
                      _setArchived(context, category, archived: false),
                    ),
                  )
                else ...[
                  LedgerMenuItem(
                    label: context.l10n.editCategory,
                    onPressed: () => onEdit(id),
                  ),
                  LedgerMenuItem(
                    label: context.l10n.archiveCategory,
                    onPressed: () => unawaited(
                      _setArchived(context, category, archived: true),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
