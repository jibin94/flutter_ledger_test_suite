import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/widget_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_visuals.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../providers/expense_provider.dart';

/// Shared Add / Edit expense form.
///
/// When [existing] is null it adds a new expense; otherwise it edits.
class AddEditExpensePage extends StatefulWidget {
  const AddEditExpensePage({super.key, this.existing});

  final Expense? existing;

  bool get isEditing => existing != null;

  @override
  State<AddEditExpensePage> createState() => _AddEditExpensePageState();
}

class _AddEditExpensePageState extends State<AddEditExpensePage> {
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late final TextEditingController _note;
  late ExpenseCategory _category;
  late DateTime _date;
  late String _paymentMethod;

  Map<String, String> _errors = const {};
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amount = TextEditingController(
      text: e != null ? _trimAmount(e.amount) : '',
    );
    _description = TextEditingController(text: e?.description ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _category = e?.category ?? ExpenseCategory.food;
    _date = e?.date ?? DateTime.now();
    _paymentMethod = e?.paymentMethod ?? AppConstants.paymentMethods.first;
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _note.dispose();
    super.dispose();
  }

  static String _trimAmount(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    final provider = context.read<ExpenseProvider>();
    final amount = double.tryParse(_amount.text.trim());

    final result = widget.isEditing
        ? await provider.updateExpense(
            id: widget.existing!.id,
            amount: amount,
            description: _description.text,
            category: _category,
            date: _date,
            note: _note.text,
            paymentMethod: _paymentMethod,
          )
        : await provider.addExpense(
            amount: amount,
            description: _description.text,
            category: _category,
            date: _date,
            note: _note.text,
            paymentMethod: _paymentMethod,
          );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _errors = result.errors;
    });

    if (result.isValid) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing ? 'Changes saved' : 'Expense added',
            ),
          ),
        );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit expense' : 'Add expense'),
      ),
      body: SafeArea(
        child: ListView(
          key: WidgetKeys.addEditForm,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _AmountCard(
              controller: _amount,
              error: _errors['amount'],
            ),
            const SizedBox(height: 22),
            _FieldLabel('Description'),
            const SizedBox(height: 8),
            _BoxedField(
              icon: Icons.edit_note,
              error: _errors['description'],
              child: TextField(
                key: WidgetKeys.descriptionField,
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration('What was it for?'),
              ),
            ),
            const SizedBox(height: 16),
            _FieldLabel('Category'),
            const SizedBox(height: 8),
            _CategorySelector(
              selected: _category,
              onSelected: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: 16),
            _FieldLabel('Date'),
            const SizedBox(height: 8),
            _DateField(date: _date, onTap: _pickDate),
            const SizedBox(height: 16),
            _FieldLabel('Payment method'),
            const SizedBox(height: 8),
            _PaymentSelector(
              selected: _paymentMethod,
              onSelected: (p) => setState(() => _paymentMethod = p),
            ),
            const SizedBox(height: 16),
            _FieldLabel('Note', optional: true),
            const SizedBox(height: 8),
            _BoxedField(
              alignTop: true,
              child: TextField(
                key: WidgetKeys.noteField,
                controller: _note,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration('Add a note'),
              ),
            ),
            const SizedBox(height: 24),
            _SubmitButton(
              label: widget.isEditing ? 'Save Changes' : 'Add Expense',
              icon: widget.isEditing ? Icons.check : Icons.add,
              busy: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        isDense: true,
        border: InputBorder.none,
        hintText: hint,
        hintStyle: const TextStyle(
          color: AppColors.textTertiary,
          fontWeight: FontWeight.w500,
        ),
      );
}

class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.controller, this.error});

  final TextEditingController controller;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: error != null ? AppColors.danger : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              const Text(
                'AMOUNT',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    AppConstants.currencySymbol,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      key: WidgetKeys.amountField,
                      controller: controller,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -1.2,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: '0',
                        hintStyle: TextStyle(color: AppColors.textTertiary),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (error != null) _ErrorText(error!),
      ],
    );
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({required this.selected, required this.onSelected});

  final ExpenseCategory selected;
  final ValueChanged<ExpenseCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      key: WidgetKeys.categoryDropdown,
      spacing: 9,
      runSpacing: 9,
      children: ExpenseCategory.values.map((c) {
        final active = c == selected;
        return GestureDetector(
          key: Key('category_option_${c.label}'),
          onTap: () => onSelected(c),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: active ? AppColors.accentSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: active ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CategoryVisuals.iconFor(c),
                  size: 19,
                  color: active ? AppColors.primary : AppColors.textMuted,
                ),
                const SizedBox(width: 8),
                Text(
                  c.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? AppColors.primary : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PaymentSelector extends StatelessWidget {
  const _PaymentSelector({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: AppConstants.paymentMethods.map((p) {
        final active = p == selected;
        return GestureDetector(
          onTap: () => onSelected(p),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: active ? AppColors.accentSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Text(
              p,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: WidgetKeys.dateField,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.event, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Text(
              DateFormatter.mediumDate(date),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right,
                size: 20, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _BoxedField extends StatelessWidget {
  const _BoxedField({
    required this.child,
    this.icon,
    this.error,
    this.alignTop = false,
  });

  final Widget child;
  final IconData? icon;
  final String? error;
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: error != null ? AppColors.danger : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment:
                alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: AppColors.textSecondary),
                const SizedBox(width: 10),
              ],
              Expanded(child: child),
            ],
          ),
        ),
        if (error != null) _ErrorText(error!),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.optional = false});

  final String text;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (optional)
          const Text(
            '  (optional)',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textTertiary,
            ),
          ),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.danger,
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.label,
    required this.icon,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: FilledButton(
        key: WidgetKeys.saveExpenseButton,
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20, color: Colors.white),
                  const SizedBox(width: 9),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
