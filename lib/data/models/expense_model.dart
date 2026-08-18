import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';

/// Hive representation of an [Expense].
///
/// Kept in the data layer so the domain entity stays free of Hive. Provides
/// mapping to/from the domain entity and a hand-written [TypeAdapter] (no
/// build_runner / code generation required).
class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.description,
    required this.amount,
    required this.categoryIndex,
    required this.dateMillis,
    required this.note,
    required this.paymentMethod,
  });

  final String id;
  final String description;
  final double amount;
  final int categoryIndex;
  final int dateMillis;
  final String note;
  final String paymentMethod;

  /// Builds a model from a domain [Expense].
  factory ExpenseModel.fromEntity(Expense e) => ExpenseModel(
        id: e.id,
        description: e.description,
        amount: e.amount,
        categoryIndex: e.category.index,
        dateMillis: e.date.millisecondsSinceEpoch,
        note: e.note,
        paymentMethod: e.paymentMethod,
      );

  /// Converts back to the domain [Expense].
  Expense toEntity() => Expense(
        id: id,
        description: description,
        amount: amount,
        category: _safeCategory(categoryIndex),
        date: DateTime.fromMillisecondsSinceEpoch(dateMillis),
        note: note,
        paymentMethod: paymentMethod,
      );

  static ExpenseCategory _safeCategory(int index) {
    if (index < 0 || index >= ExpenseCategory.values.length) {
      return ExpenseCategory.other;
    }
    return ExpenseCategory.values[index];
  }
}

/// Hand-written adapter that serialises [ExpenseModel] to a Hive box.
class ExpenseModelAdapter extends TypeAdapter<ExpenseModel> {
  @override
  final int typeId = AppConstants.expenseTypeId;

  @override
  ExpenseModel read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < fieldCount; i++) reader.readByte(): reader.read(),
    };
    return ExpenseModel(
      id: fields[0] as String,
      description: fields[1] as String,
      amount: (fields[2] as num).toDouble(),
      categoryIndex: fields[3] as int,
      dateMillis: fields[4] as int,
      note: (fields[5] as String?) ?? '',
      paymentMethod: (fields[6] as String?) ?? 'UPI',
    );
  }

  @override
  void write(BinaryWriter writer, ExpenseModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.categoryIndex)
      ..writeByte(4)
      ..write(obj.dateMillis)
      ..writeByte(5)
      ..write(obj.note)
      ..writeByte(6)
      ..write(obj.paymentMethod);
  }
}
