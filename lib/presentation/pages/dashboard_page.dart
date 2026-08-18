import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/widget_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../providers/expense_provider.dart';
import '../widgets/category_breakdown_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_list_item.dart';
import '../widgets/summary_card.dart';
import 'expense_details_page.dart';

/// Home / dashboard tab.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onSeeAllExpenses});

  /// Switches the bottom navigation to the Expenses tab.
  final VoidCallback onSeeAllExpenses;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    if (provider.isLoading && provider.allExpenses.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.hasError) {
      return _DashboardError(onRetry: provider.refresh, message: provider.errorMessage);
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        key: WidgetKeys.dashboardList,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          _Header(month: DateFormatter.monthLabel(DateTime.now())),
          const SizedBox(height: 20),
          _Greeting(),
          const SizedBox(height: 18),
          SummaryCard(
            totalSpent: provider.totalSpent,
            todaySpent: provider.todaySpent,
            transactionCount: provider.transactionCount,
          ),
          const SizedBox(height: 22),
          if (provider.categoryBreakdown.isNotEmpty) ...[
            _SectionHeader(
              title: 'Spending by category',
              trailingText: DateFormatter.monthLabel(DateTime.now()),
            ),
            const SizedBox(height: 14),
            CategoryBreakdownCard(stats: provider.categoryBreakdown),
            const SizedBox(height: 22),
          ],
          _SectionHeader(
            title: 'Recent transactions',
            onTrailingTap: onSeeAllExpenses,
            trailingAction: 'See all',
          ),
          const SizedBox(height: 14),
          if (provider.recentTransactions.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long,
              title: 'No expenses yet',
              message: 'Add your first expense to see it here.',
            )
          else
            ...provider.recentTransactions.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ExpenseListItem(
                  expense: e,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ExpenseDetailsPage(expenseId: e.id),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.month});

  final String month;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.account_balance_wallet,
              size: 18, color: Colors.white),
        ),
        const SizedBox(width: 9),
        const Text(
          AppConstants.appName,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.calendar_month, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                month,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormatter.greeting(),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          AppConstants.userName,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.trailingText,
    this.trailingAction,
    this.onTrailingTap,
  });

  final String title;
  final String? trailingText;
  final String? trailingAction;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (trailingAction != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(
              trailingAction!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          )
        else if (trailingText != null)
          Text(
            trailingText!,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: EmptyState(
          icon: Icons.error_outline,
          title: 'Something went wrong',
          message: message ?? 'We could not load your expenses.',
          actionLabel: 'Retry',
          onAction: onRetry,
        ),
      ),
    );
  }
}
