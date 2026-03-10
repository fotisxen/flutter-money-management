import 'package:hive/hive.dart';

part 'models.g.dart';

@HiveType(typeId: 0)
class Expense extends HiveObject {
  @HiveField(0)
  String description;

  @HiveField(1)
  String category;

  @HiveField(2)
  double amount;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  bool splitWithOlia;

  Expense({
    required this.description,
    required this.category,
    required this.amount,
    required this.date,
    required this.splitWithOlia,
  });
}

@HiveType(typeId: 1)
class Income extends HiveObject {
  @HiveField(0)
  String description;

  @HiveField(1)
  String category;

  @HiveField(2)
  double amount;

  @HiveField(3)
  DateTime date;

  Income({
    required this.description,
    required this.category,
    required this.amount,
    required this.date,
  });
}

const List<String> expenseCategories = [
  'Σούπερ',
  'Διασκέδαση',
  'Φαγητό',
  'Βενζίνη',
  'Λογαριασμοί',
  'Έξτρα',
];

const List<String> incomeCategories = [
  'Finartix',
  'Opensite',
  'Μπασκετ',
  'Έξτρα',
];