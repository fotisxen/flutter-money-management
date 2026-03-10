import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:money_management/transcation_modal.dart';
import '../models.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double totalIncome = 0;
  double myExpenses = 0;
  double oliaExpenses = 0;
  Map<String, double> incomeByCategory = {};
  Map<String, double> myExpensesByCategory = {};
  Map<String, double> oliaExpensesByCategory = {};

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
      if (transaction is Income) {
        income += transaction.amount;

        incomeCat.update(
          transaction.category,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      } else if (transaction is Expense) {
        if (transaction.splitWithOlia) {
          oliaExp += transaction.amount;

          oliaExpCat.update(
            transaction.description,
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

  void _openTransactionsModal(bool forOlia) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return TransactionModal(forOlia: forOlia);
      },
    );
  }

  Widget buildCategoryList(Map<String, double> categories) {
    return Column(
      children:
          categories.entries.map((entry) {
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
      appBar: AppBar(title: Text('Αρχική')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 300,
                child: GestureDetector(
                  onTap: () => _openTransactionsModal(false),
                  child: Card(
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
                          Text(
                            'Τα Έξοδά Μου: €${myExpenses.toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 300,
                child: GestureDetector(
                  onTap: () => _openTransactionsModal(true),
                  child: Card(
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
                          Text(
                            'Έξοδα Όλιας: €${oliaExpenses.toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
