import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models.dart';

class AddTransactionScreen extends StatefulWidget {
  @override
  _AddTransactionScreenState createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  bool splitWithOlia = false;
  String transactionType = 'Έσοδα';
  String selectedCategory = '';
  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  void _saveTransaction() async {
    try {
      final box = await Hive.openBox('transactions');

      if (transactionType == 'Έσοδα') {
        final income = Income(
          description: titleController.text,
          category: selectedCategory,
          amount: double.parse(amountController.text),
          date: DateTime.now(),
        );
        await box.add(income);
      } else {
        final amount = double.parse(amountController.text);
        
        final expense = Expense(
          description: titleController.text,
          category: selectedCategory,
          amount: splitWithOlia ? amount / 2 : amount,
          date: DateTime.now(),
          splitWithOlia: splitWithOlia,
        );
        await box.add(expense);

        if (splitWithOlia) {
          final oliaExpense = Expense(
            description: '${titleController.text} (Όλια)',
            category: selectedCategory,
            amount: amount / 2,
            date: DateTime.now(),
            splitWithOlia: false,
          );
          await box.add(oliaExpense);
        }
      }
      FocusScope.of(context).unfocus();
      titleController.clear();
      amountController.clear();
      setState(() {
        selectedCategory = '';
        splitWithOlia = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Η συναλλαγή αποθηκεύτηκε με επιτυχία!')),
      );
    } catch (e) {
      print('Error saving transaction: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving transaction: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = transactionType == 'Έσοδα'
        ? incomeCategories
        : expenseCategories;

    return Scaffold(
      appBar: AppBar(
        title: Text('Προσθήκη Συναλλαγής'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        transactionType = 'Έσοδα';
                        selectedCategory = '';
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: transactionType == 'Έσοδα' ? Colors.teal : Colors.grey,
                    ),
                    child: Text('Έσοδα'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        transactionType = 'Έξοδα';
                        selectedCategory = '';
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: transactionType == 'Έξοδα' ? Colors.teal : Colors.grey,
                    ),
                    child: Text('Έξοδα'),
                  ),
                ],
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedCategory.isEmpty ? null : selectedCategory,
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                decoration: InputDecoration(labelText: 'Κατηγορία'),
              ),
              SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: 'Τίτλος'),
              ),
              SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Ποσό'),
              ),
              if (transactionType == 'Έξοδα')
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Μοιραστείτε με την Όλια'),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          splitWithOlia = !splitWithOlia;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: splitWithOlia ? Colors.teal : Colors.grey,
                      ),
                      child: Text(splitWithOlia ? 'Ναι' : 'Όχι'),
                    ),
                  ],
                ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveTransaction,
                child: Text('Προσθήκη Συναλλαγής'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}