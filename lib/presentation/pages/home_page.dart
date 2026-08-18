import 'package:flutter/material.dart';

import '../../core/constants/widget_keys.dart';
import '../../core/theme/app_colors.dart';
import 'add_edit_expense_page.dart';
import 'dashboard_page.dart';
import 'expenses_page.dart';
import 'insights_page.dart';

/// App shell: bottom navigation between Home, Expenses and Insights,
/// plus the Add Expense FAB (shown on Home and Expenses).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  void _setIndex(int i) => setState(() => _index = i);

  Future<void> _openAddExpense() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEditExpensePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(onSeeAllExpenses: () => _setIndex(1)),
      const ExpensesPage(),
      const InsightsPage(),
    ];

    final showFab = _index == 0 || _index == 1;

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: showFab
          ? FloatingActionButton(
              key: WidgetKeys.addExpenseFab,
              onPressed: _openAddExpense,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.add, size: 28),
            )
          : null,
      bottomNavigationBar: _BottomNav(
        index: _index,
        onChanged: _setIndex,
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (key: WidgetKeys.navHome, icon: Icons.home_rounded, label: 'Home'),
    (key: WidgetKeys.navExpenses, icon: Icons.receipt_long, label: 'Expenses'),
    (key: WidgetKeys.navInsights, icon: Icons.pie_chart, label: 'Insights'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    itemKey: _items[i].key,
                    icon: _items[i].icon,
                    label: _items[i].label,
                    active: i == index,
                    onTap: () => onChanged(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.itemKey,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final Key itemKey;
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.textTertiary;
    return InkWell(
      key: itemKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
