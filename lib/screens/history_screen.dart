import 'package:flutter/material.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import '../models.dart';
import 'package:hive/hive.dart';

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  double totalIncome = 0;
  double myExpenses = 0;
  double oliaExpenses = 0;
  Map<String, double> incomeByCategory = {};
  Map<String, double> myExpensesByCategory = {};
  Map<String, double> oliaExpensesByCategory = {};

  DateTime selectedMonth = DateTime.now();

   @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

 void _loadTransactions() async {
  final box = await Hive.openBox('transactions');

  double income = 0;
  double myExp = 0;
  double oliaExp = 0;

  Map<String, double> incomeCat = {};
  Map<String, double> myExpCat = {};
  Map<String, double> oliaExpCat = {};

  for (var transaction in box.values) {

  DateTime date = transaction.date;

  // FILTER BY MONTH
  if (date.year != selectedMonth.year || date.month != selectedMonth.month) {
    continue;
  }

  if (transaction is Income) {
    income += transaction.amount;

    incomeCat.update(
      transaction.category,
      (value) => value + transaction.amount,
      ifAbsent: () => transaction.amount,
    );
  } 
  else if (transaction is Expense) {
    if (transaction.splitWithOlia) {
      oliaExp += transaction.amount;

      oliaExpCat.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    } else {
      myExp += transaction.amount;

      myExpCat.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
  }
}

  setState(() {
    totalIncome = income;
    myExpenses = myExp;
    oliaExpenses = oliaExp;

    incomeByCategory = incomeCat;
    myExpensesByCategory = myExpCat;
    oliaExpensesByCategory = oliaExpCat;
  });
}

  Widget buildCategoryList(Map<String, double> categories) {
  return Column(
    children: categories.entries.map((entry) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(entry.key),
          Text('€${entry.value.toStringAsFixed(2)}'),
        ],
      );
    }).toList(),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ιστορικό'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Μήνας: ${selectedMonth.month}/${selectedMonth.year}',
                  style: TextStyle(fontSize: 16),
                ),
                ElevatedButton(
                  onPressed: () async {
                    DateTime? picked = await showMonthPicker(
                      context: context,
                      initialDate: selectedMonth,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null && picked != selectedMonth) {
                      setState(() {
                        selectedMonth = DateTime(picked.year, picked.month);
                      });
                       _loadTransactions();
                    }
                  },
                  child: Text('Επιλογή Μήνα'),
                ),
              ],
            ),
            SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      'Ξεν',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
    SizedBox(height: 8),

    buildCategoryList(incomeByCategory),

    SizedBox(height: 10),
    Text('Έσοδα: €${totalIncome.toStringAsFixed(2)}'),

    SizedBox(height: 10),

    buildCategoryList(myExpensesByCategory),

    SizedBox(height: 10),
    Text('Τα Έξοδά Μου: €${myExpenses.toStringAsFixed(2)}'),
  ],
)

                  ),
                ),
                  SizedBox(height: 16),
                  Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      'Όλια',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
    SizedBox(height: 8),

    buildCategoryList(oliaExpensesByCategory),

    SizedBox(height: 10),
    Text('Έξοδα Όλιας: €${oliaExpenses.toStringAsFixed(2)}'),
  ],
)

                  ),
                ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}