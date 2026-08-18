import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/widget_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_category.dart';
import '../providers/expense_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_list_item.dart';
import 'expense_details_page.dart';

/// Expenses tab: search + category filters + list.
class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: context.read<ExpenseProvider>().query);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final visible = provider.visibleExpenses;
    final filterLabel = provider.activeFilter?.label ?? 'All';
    final total = visible.fold<double>(0, (s, e) => s + e.amount);

    // Keep the field in sync when the query is cleared programmatically.
    if (_searchController.text != provider.query) {
      _searchController.value = TextEditingValue(
        text: provider.query,
        selection: TextSelection.collapsed(offset: provider.query.length),
      );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  summary: '${visible.length} '
                      '${visible.length == 1 ? 'expense' : 'expenses'} · $filterLabel',
                  total: CurrencyFormatter.format(total),
                ),
                const SizedBox(height: 16),
                _SearchField(
                  controller: _searchController,
                  onChanged: provider.searchExpenses,
                  onClear: () {
                    _searchController.clear();
                    provider.clearSearch();
                  },
                  showClear: provider.query.isNotEmpty,
                ),
                const SizedBox(height: 14),
                _FilterChips(
                  active: provider.activeFilter,
                  onSelected: provider.filterByCategory,
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? _EmptyResults(provider: provider)
                : ListView.separated(
                    key: WidgetKeys.expenseList,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final e = visible[index];
                      return ExpenseListItem(
                        expense: e,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ExpenseDetailsPage(expenseId: e.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.summary, required this.total});

  final String summary;
  final String total;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Expenses',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                summary,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Text(
          total,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.showClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool showClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: WidgetKeys.searchExpenseField,
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search expenses',
                hintStyle: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (showClear)
            GestureDetector(
              onTap: onClear,
              child: const Icon(Icons.close,
                  size: 19, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.active, required this.onSelected});

  final ExpenseCategory? active;
  final ValueChanged<ExpenseCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    // null represents "All".
    final options = <ExpenseCategory?>[null, ...ExpenseCategory.values];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final label = option?.label ?? 'All';
          final selected = option == active;
          return GestureDetector(
            key: WidgetKeys.filterChip(label),
            onTap: () => onSelected(option),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.provider});

  final ExpenseProvider provider;

  @override
  Widget build(BuildContext context) {
    final hasQuery = provider.query.isNotEmpty;
    final hasFilter = provider.activeFilter != null;

    String message;
    if (hasQuery) {
      message = 'No expenses match "${provider.query}". '
          'Try a different search term.';
    } else if (hasFilter) {
      message =
          'No ${provider.activeFilter!.label} expenses yet. Add one to get started.';
    } else {
      message = 'Add your first expense to get started.';
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        EmptyState(
          icon: Icons.receipt_long,
          title: 'No expenses found',
          message: message,
        ),
      ],
    );
  }
}
