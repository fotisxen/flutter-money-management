import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models.dart';

class TransactionModal extends StatefulWidget {
  final bool forOlia;

  const TransactionModal({Key? key, required this.forOlia}) : super(key: key);

  @override
  _TransactionModalState createState() => _TransactionModalState();
}

class _TransactionModalState extends State<TransactionModal> {
  late Box box;

  @override
  void initState() {
    super.initState();
    _openBox();
  }

  void _openBox() async {
    box = await Hive.openBox('transactions');
    if (mounted) setState(() {}); // rebuild after box opens
  }

  @override
  Widget build(BuildContext context) {
    if (!Hive.isBoxOpen('transactions')) {
      return Center(child: CircularProgressIndicator());
    }

    return ValueListenableBuilder(
      valueListenable: box.listenable(), // needs hive_flutter import
      builder: (context, Box box, _) {
        final allTransactions = box.values.toList();
        final incomes = allTransactions.where((t) => t is Income && !widget.forOlia).toList();
        final expenses = allTransactions.where((t) {
          if (t is! Expense) return false;
          return widget.forOlia ? t.description.contains('(Όλια)') : !t.description.contains('(Όλια)');
        }).toList();

        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: EdgeInsets.all(16),
          child: ListView(
            children: [
              if (!widget.forOlia)
                ExpansionTile(
                  title: Text('Έσοδα'),
                  children: incomes.map((t) => _transactionTile(context, t)).toList(),
                ),
              ExpansionTile(
                title: Text('Έξοδα'),
                children: expenses.map((t) => _transactionTile(context, t)).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _transactionTile(BuildContext context, dynamic transaction) {
    return ListTile(
      title: Text(transaction.description),
      subtitle: Text(transaction.category),
      trailing: Text('€${transaction.amount.toStringAsFixed(2)}'),
      onTap: () => _openEditDialog(context, transaction),
    );
  }

  void _openEditDialog(BuildContext context, dynamic transaction) {
    final titleController = TextEditingController(text: transaction.description);
    final amountController = TextEditingController(text: transaction.amount.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Επεξεργασία'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: InputDecoration(labelText: 'Τίτλος')),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Ποσό'),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: Text('Διαγραφή'),
            onPressed: () async {
              try {
                await (transaction as HiveObject).delete();
                Navigator.pop(context);
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error deleting: $e')));
              }
            },
          ),
          TextButton(
            child: Text('Αποθήκευση'),
            onPressed: () async {
              try {
                if (transaction is Income || transaction is Expense) {
                  transaction.description = titleController.text;
                  transaction.amount = double.parse(amountController.text);
                  await transaction.save();
                }
                Navigator.pop(context);
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving: $e')));
              }
            },
          ),
        ],
      ),
    );
  }
}