
import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> appNavigatorKey =
    GlobalKey<NavigatorState>();

void main() {
  runApp(const ExpenseApp());
}

const purple = Color(0xFF6558F5);
const bg = Color(0xFFF5F6FA);

class Transaction {
  final int id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final bool income;

  Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.income,
  });
}

class ExpenseApp extends StatefulWidget {
  const ExpenseApp({super.key});

  @override
  State<ExpenseApp> createState() => _ExpenseAppState();
}

class _ExpenseAppState extends State<ExpenseApp> {
  int tab = 0;
  double budget = 50000;

  final List<Transaction> transactions = [
    Transaction(
      id: 1,
      title: 'Monthly Salary',
      category: 'Salary',
      amount: 80000,
      date: DateTime.now(),
      income: true,
    ),
    Transaction(
      id: 2,
      title: 'Grocery Shopping',
      category: 'Food',
      amount: 3500,
      date: DateTime.now(),
      income: false,
    ),
    Transaction(
      id: 3,
      title: 'Transport',
      category: 'Transport',
      amount: 1200,
      date: DateTime.now(),
      income: false,
    ),
    Transaction(
      id: 4,
      title: 'Shopping',
      category: 'Shopping',
      amount: 2500,
      date: DateTime.now(),
      income: false,
    ),
  ];

  double get income => transactions
      .where((e) => e.income)
      .fold(0, (sum, e) => sum + e.amount);

  double get expense => transactions
      .where((e) => !e.income)
      .fold(0, (sum, e) => sum + e.amount);

  double get balance => income - expense;

  double get monthlyExpense => transactions
      .where((e) =>
          !e.income &&
          e.date.month == DateTime.now().month &&
          e.date.year == DateTime.now().year)
      .fold(0, (sum, e) => sum + e.amount);

  void addTransaction(
    String title,
    double amount,
    String category,
    DateTime date,
    bool isIncome,
  ) {
    setState(() {
      transactions.insert(
        0,
        Transaction(
          id: DateTime.now().microsecondsSinceEpoch,
          title: title,
          amount: amount,
          category: category,
          date: date,
          income: isIncome,
        ),
      );
    });
  }

  void openAdd() {
    final navigatorContext =
        appNavigatorKey.currentState?.overlay?.context;

    if (navigatorContext == null) return;

    showModalBottomSheet(
      context: navigatorContext,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddScreen(
        onSave: addTransaction,
      ),
    );
  }

  void updateBudget() {
    final controller = TextEditingController(
      text: budget.toStringAsFixed(0),
    );

    showDialog(
      context: appNavigatorKey.currentState!.overlay!.context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Monthly Budget'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Enter budget (Rs.)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);

              if (value != null && value > 0) {
                setState(() => budget = value);
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        balance: balance,
        income: income,
        expense: expense,
        transactions: transactions,
        budget: budget,
        monthlyExpense: monthlyExpense,
        onAdd: openAdd,
        onHistory: () => setState(() => tab = 1),
        onBudget: updateBudget,
      ),
      HistoryScreen(
        transactions: transactions,
        onDelete: (id) {
          setState(() {
            transactions.removeWhere((e) => e.id == id);
          });
        },
      ),
      const SizedBox(),
      ReportsScreen(
        transactions: transactions,
        budget: budget,
        monthlyExpense: monthlyExpense,
        onBudget: updateBudget,
      ),
      ProfileScreen(
        balance: balance,
        income: income,
        expense: expense,
      ),
    ];

    return MaterialApp(
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorSchemeSeed: purple,
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          elevation: 0,
        ),
      ),
      home: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: tab == 2 ? 0 : tab,
            children: pages,
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: tab,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: purple,
          unselectedItemColor: Colors.grey,
          onTap: (index) {
            if (index == 2) {
              openAdd();
            } else {
              setState(() => tab = index);
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle, size: 35),
              label: 'Add',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Reports',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// HOME SCREEN

class HomeScreen extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;
  final double budget;
  final double monthlyExpense;
  final List<Transaction> transactions;
  final VoidCallback onAdd;
  final VoidCallback onHistory;
  final VoidCallback onBudget;

  const HomeScreen({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
    required this.budget,
    required this.monthlyExpense,
    required this.transactions,
    required this.onAdd,
    required this.onHistory,
    required this.onBudget,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Welcome Back!',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 5),
        const Text(
          'My Dashboard',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),

        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [purple, Color(0xFF9387FF)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Balance',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Rs. ${balance.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(child: balanceItem('Income', income)),
                  Expanded(child: balanceItem('Expense', expense)),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),
        const Text(
          'Overview',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),

        Row(
          children: [
            Expanded(
              child: summaryCard(
                'Income',
                income,
                Icons.trending_up,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: summaryCard(
                'Expenses',
                expense,
                Icons.trending_down,
                Colors.red,
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Monthly Budget',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: onBudget,
              child: const Text('Edit'),
            ),
          ],
        ),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Spent: Rs. ${monthlyExpense.toStringAsFixed(0)}'),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: budget <= 0
                    ? 0
                    : (monthlyExpense / budget).clamp(0.0, 1.0),
                minHeight: 10,
                color: monthlyExpense > budget ? Colors.red : purple,
              ),
              const SizedBox(height: 10),
              Text(
                'Remaining: Rs. ${(budget - monthlyExpense).toStringAsFixed(0)}',
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: onHistory,
              child: const Text('See All'),
            ),
          ],
        ),

        if (transactions.isEmpty)
          const Center(child: Text('No transactions yet'))
        else
          ...transactions.take(4).map(
                (e) => TransactionTile(transaction: e),
              ),

        const SizedBox(height: 15),
        SizedBox(
          height: 52,
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add Transaction'),
            style: ElevatedButton.styleFrom(
              backgroundColor: purple,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

// ADD TRANSACTION SCREEN

class AddScreen extends StatefulWidget {
  final Function(String, double, String, DateTime, bool) onSave;

  const AddScreen({
    super.key,
    required this.onSave,
  });

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  bool isIncome = false;
  String category = 'Food';
  DateTime date = DateTime.now();

  final expenses = [
    'Food',
    'Shopping',
    'Transport',
    'Bills',
    'Health',
    'Education',
    'Entertainment',
    'Other',
  ];

  final incomes = [
    'Salary',
    'Business',
    'Freelance',
    'Gift',
    'Other',
  ];

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() => date = picked);
    }
  }

  void save() {
    if (!formKey.currentState!.validate()) return;

    widget.onSave(
      titleController.text.trim(),
      double.parse(amountController.text),
      category,
      date,
      isIncome,
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = isIncome ? incomes : expenses;

    return Container(
      padding: EdgeInsets.fromLTRB(
        22,
        22,
        22,
        MediaQuery.of(context).viewInsets.bottom + 25,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add Transaction',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(child: typeButton('Expense', false)),
                  const SizedBox(width: 12),
                  Expanded(child: typeButton('Income', true)),
                ],
              ),

              const SizedBox(height: 20),
              const Text('Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: 'Enter title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty
                        ? 'Enter title'
                        : null,
              ),

              const SizedBox(height: 16),
              const Text('Amount'),
              const SizedBox(height: 8),
              TextFormField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  prefixText: 'Rs. ',
                  hintText: 'Enter amount',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final value = double.tryParse(v ?? '');

                  if (value == null || value <= 0) {
                    return 'Enter valid amount';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),
              const Text('Category'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: category,
                isExpanded: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: categories.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => category = v);
                  }
                },
              ),

              const SizedBox(height: 16),
              const Text('Date'),
              OutlinedButton.icon(
                onPressed: pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  '${date.day}/${date.month}/${date.year}',
                ),
              ),

              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save Transaction'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget typeButton(String title, bool income) {
    final selected = isIncome == income;
    final color = income ? Colors.green : Colors.redAccent;

    return GestureDetector(
      onTap: () {
        setState(() {
          isIncome = income;
          category = income ? 'Salary' : 'Food';
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// HISTORY SCREEN

class HistoryScreen extends StatefulWidget {
  final List<Transaction> transactions;
  final Function(int) onDelete;

  const HistoryScreen({
    super.key,
    required this.transactions,
    required this.onDelete,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String search = '';
  String filter = 'All';

  @override
  Widget build(BuildContext context) {
    final list = widget.transactions.where((e) {
      final matchSearch =
          e.title.toLowerCase().contains(search.toLowerCase()) ||
          e.category.toLowerCase().contains(search.toLowerCase());

      final matchFilter = filter == 'All' ||
          (filter == 'Income' && e.income) ||
          (filter == 'Expense' && !e.income);

      return matchSearch && matchFilter;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Transaction History',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          TextField(
            decoration: const InputDecoration(
              hintText: 'Search transactions',
              prefixIcon: Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => search = v),
          ),

          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            children: ['All', 'Income', 'Expense'].map((v) {
              return ChoiceChip(
                label: Text(v),
                selected: filter == v,
                onSelected: (_) => setState(() => filter = v),
              );
            }).toList(),
          ),

          const SizedBox(height: 15),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No transactions found'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final item = list[i];

                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.red,
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) => widget.onDelete(item.id),
                        child: TransactionTile(transaction: item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// REPORTS SCREEN

class ReportsScreen extends StatelessWidget {
  final List<Transaction> transactions;
  final double budget;
  final double monthlyExpense;
  final VoidCallback onBudget;

  const ReportsScreen({
    super.key,
    required this.transactions,
    required this.budget,
    required this.monthlyExpense,
    required this.onBudget,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, double> categories = {};

    for (final e in transactions.where((e) => !e.income)) {
      categories[e.category] =
          (categories[e.category] ?? 0) + e.amount;
    }

    final maxValue = categories.values.isEmpty
        ? 1.0
        : categories.values.reduce((a, b) => a > b ? a : b);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Reports & Analytics',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),

        const Text(
          'Category-wise Expenses',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        if (categories.isEmpty)
          const Text('No expenses available')
        else
          ...categories.entries.map((e) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(e.key)),
                      Text('Rs. ${e.value.toStringAsFixed(0)}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: e.value / maxValue,
                    minHeight: 12,
                    color: purple,
                    backgroundColor: Colors.grey.shade200,
                  ),
                ],
              ),
            );
          }),

        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Monthly Budget',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Text('Budget: Rs. ${budget.toStringAsFixed(0)}'),
              Text('Spent: Rs. ${monthlyExpense.toStringAsFixed(0)}'),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: budget <= 0
                    ? 0
                    : (monthlyExpense / budget).clamp(0.0, 1.0),
                minHeight: 10,
              ),
              TextButton(
                onPressed: onBudget,
                child: const Text('Edit Budget'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// PROFILE SCREEN

class ProfileScreen extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;

  const ProfileScreen({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(25),
      children: [
        const SizedBox(height: 30),
        const CircleAvatar(
          radius: 48,
          backgroundColor: Color(0xFFE9E5FF),
          child: Icon(Icons.person, size: 55, color: purple),
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'My Profile',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
        ),
        const Center(
          child: Text(
            'Expense Tracker User',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 30),

        profileTile('Current Balance', balance),
        profileTile('Total Income', income),
        profileTile('Total Expenses', expense),

        profileOption(Icons.settings, 'Settings'),
        profileOption(Icons.help_outline, 'Help & Support'),
        profileOption(Icons.info_outline, 'About App'),
      ],
    );
  }
}

// COMMON WIDGETS

Widget balanceItem(String title, double amount) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 5),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'Rs. ${amount.toStringAsFixed(0)}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  );
}

Widget summaryCard(
  String title,
  double amount,
  IconData icon,
  Color color,
) {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'Rs. ${amount.toStringAsFixed(0)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ),
      ],
    ),
  );
}

class TransactionTile extends StatelessWidget {
  final Transaction transaction;

  const TransactionTile({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final color = transaction.income ? Colors.green : Colors.redAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.12),
            child: Icon(
              transaction.income
                  ? Icons.account_balance_wallet
                  : Icons.shopping_bag,
              color: color,
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  '${transaction.category} • ${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '${transaction.income ? '+' : '-'} Rs. ${transaction.amount.toStringAsFixed(0)}',
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget profileTile(String title, double amount) {
  return Container(
    padding: const EdgeInsets.all(17),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      children: [
        Expanded(child: Text(title)),
        Flexible(
          child: Text(
            'Rs. ${amount.toStringAsFixed(0)}',
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}

Widget profileOption(IconData icon, String title) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      children: [
        Icon(icon, color: purple),
        const SizedBox(width: 15),
        Text(title),
        const Spacer(),
        const Icon(Icons.arrow_forward_ios, size: 15),
      ],
    ),
  );
}
