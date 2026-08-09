import 'package:flutter/material.dart';

void main() {
  runApp(const WalletApp());
}

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Wallet',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const WalletHome(),
    );
  }
}

class WalletHome extends StatefulWidget {
  const WalletHome({super.key});

  @override
  State<WalletHome> createState() => _WalletHomeState();
}

class _WalletHomeState extends State<WalletHome> {
  int selectedIndex = 0;
  double balance = 25000.00;
  bool hideBalance = false;

  final List<TransactionData> transactions = [
    TransactionData(
      title: 'Payment Sent',
      subtitle: 'Rahul',
      amount: -500,
      date: 'Today',
      icon: Icons.arrow_upward,
    ),
    TransactionData(
      title: 'Money Received',
      subtitle: 'Aman',
      amount: 2000,
      date: 'Yesterday',
      icon: Icons.arrow_downward,
    ),
    TransactionData(
      title: 'Payment Sent',
      subtitle: 'Amazon',
      amount: -1200,
      date: '2 days ago',
      icon: Icons.shopping_bag,
    ),
  ];

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void addMoney(double amount) {
    setState(() {
      balance += amount;

      transactions.insert(
        0,
        TransactionData(
          title: 'Money Added',
          subtitle: 'Wallet Top Up',
          amount: amount,
          date: 'Just now',
          icon: Icons.add_circle,
        ),
      );
    });

    showMessage(
      '₹${amount.toStringAsFixed(2)} added successfully',
    );
  }

  void sendMoney(String recipient, double amount) {
    if (amount > balance) {
      showMessage('Insufficient balance');
      return;
    }

    setState(() {
      balance -= amount;

      transactions.insert(
        0,
        TransactionData(
          title: 'Payment Sent',
          subtitle: recipient,
          amount: -amount,
          date: 'Just now',
          icon: Icons.send,
        ),
      );
    });

    showMessage(
      '₹${amount.toStringAsFixed(2)} sent to $recipient',
    );
  }

  void receiveMoney(double amount, String sender) {
    setState(() {
      balance += amount;

      transactions.insert(
        0,
        TransactionData(
          title: 'Money Received',
          subtitle: sender,
          amount: amount,
          date: 'Just now',
          icon: Icons.call_received,
        ),
      );
    });

    showMessage(
      '₹${amount.toStringAsFixed(2)} received from $sender',
    );
  }

  void openAddMoney() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Money'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₹ ',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount =
                    double.tryParse(controller.text) ?? 0;

                if (amount > 0) {
                  Navigator.pop(context);
                  addMoney(amount);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePageContent(
        balance: balance,
        hideBalance: hideBalance,
        transactions: transactions,
        onToggleBalance: () {
          setState(() {
            hideBalance = !hideBalance;
          });
        },
        onSend: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return SendMoneyPage(
                  balance: balance,
                );
              },
            ),
          );

          if (result != null && result is Map) {
            sendMoney(
              result['recipient'],
              result['amount'],
            );
          }
        },
        onReceive: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return const ReceiveMoneyPage();
              },
            ),
          );

          if (result != null && result is Map) {
            receiveMoney(
              result['amount'],
              result['sender'],
            );
          }
        },
        onAddMoney: openAddMoney,
        onViewHistory: () {
          setState(() {
            selectedIndex = 1;
          });
        },
      ),
      HistoryPage(
        transactions: transactions,
        onClear: () {
          setState(() {
            transactions.clear();
          });
          showMessage('Transaction history cleared');
        },
      ),
      const ProfilePage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomePageContent extends StatelessWidget {
  final double balance;
  final bool hideBalance;
  final List<TransactionData> transactions;
  final VoidCallback onToggleBalance;
  final VoidCallback onSend;
  final VoidCallback onReceive;
  final VoidCallback onAddMoney;
  final VoidCallback onViewHistory;

  const HomePageContent({
    super.key,
    required this.balance,
    required this.hideBalance,
    required this.transactions,
    required this.onToggleBalance,
    required this.onSend,
    required this.onReceive,
    required this.onAddMoney,
    required this.onViewHistory,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),

          const Text(
            'My Wallet',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Welcome back!',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 25),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.indigo,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Available Balance',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      hideBalance
                          ? '₹ ••••••'
                          : '₹${balance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: onToggleBalance,
                      icon: Icon(
                        hideBalance
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onAddMoney,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Money'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.indigo,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onSend,
                  icon: const Icon(Icons.send),
                  label: const Text('Send'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onReceive,
                  icon: const Icon(Icons.call_received),
                  label: const Text('Receive'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: onViewHistory,
                child: const Text('View All'),
              ),
            ],
          ),

          const SizedBox(height: 10),

          if (transactions.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'No transactions yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),

          ...transactions.take(3).map(
            (transaction) {
              return TransactionTile(
                transaction: transaction,
              );
            },
          ),
        ],
      ),
    );
  }
}

class SendMoneyPage extends StatefulWidget {
  final double balance;

  const SendMoneyPage({
    super.key,
    required this.balance,
  });

  @override
  State<SendMoneyPage> createState() =>
      _SendMoneyPageState();
}

class _SendMoneyPageState extends State<SendMoneyPage> {
  final recipientController = TextEditingController();
  final amountController = TextEditingController();

  void send() {
    final recipient =
        recipientController.text.trim();

    final amount =
        double.tryParse(amountController.text);

    if (recipient.isEmpty) {
      showMessage('Please enter recipient');
      return;
    }

    if (amount == null || amount <= 0) {
      showMessage('Please enter a valid amount');
      return;
    }

    if (amount > widget.balance) {
      showMessage('Insufficient balance');
      return;
    }

    Navigator.pop(
      context,
      {
        'recipient': recipient,
        'amount': amount,
      },
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  void dispose() {
    recipientController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Money'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.send,
              size: 80,
              color: Colors.indigo,
            ),

            const SizedBox(height: 20),

            TextField(
              controller: recipientController,
              decoration: const InputDecoration(
                labelText: 'Recipient',
                hintText:
                    'Name or phone number',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: amountController,
              keyboardType:
                  TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                hintText: 'Enter amount',
                prefixIcon:
                    Icon(Icons.currency_rupee),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: send,
                icon: const Icon(Icons.send),
                label: const Text('Send Money'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReceiveMoneyPage extends StatelessWidget {
  const ReceiveMoneyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receive Money'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Text(
              'Receive Money',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.indigo,
                  width: 2,
                ),
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.qr_code_2,
                    size: 200,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'MYWALLET@DEMO',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content:
                          Text('Payment ID copied'),
                    ),
                  );
                },
                icon: const Icon(Icons.copy),
                label:
                    const Text('Copy Payment ID'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  final List<TransactionData> transactions;
  final VoidCallback onClear;

  const HistoryPage({
    super.key,
    required this.transactions,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Transaction History'),
        actions: [
          if (transactions.isNotEmpty)
            IconButton(
              onPressed: onClear,
              icon: const Icon(
                Icons.delete_outline,
              ),
            ),
        ],
      ),
      body: transactions.isEmpty
          ? const Center(
              child: Text(
                'No transactions',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.grey,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                return TransactionTile(
                  transaction:
                      transactions[index],
                );
              },
            ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionData transaction;

  const TransactionTile({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final positive =
        transaction.amount > 0;

    return Card(
      margin:
          const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(transaction.icon),
        ),
        title: Text(
          transaction.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${transaction.subtitle} • ${transaction.date}',
        ),
        trailing: Text(
          '${positive ? '+' : '-'} ₹${transaction.amount.abs().toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: positive
                ? Colors.green
                : Colors.red,
          ),
        ),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          const CircleAvatar(
            radius: 50,
            child: Icon(
              Icons.person,
              size: 55,
            ),
          ),

          const SizedBox(height: 15),

          const Center(
            child: Text(
              'Ali',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Center(
            child: Text(
              'My Wallet User',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 30),

          ListTile(
            leading:
                const Icon(Icons.person_outline),
            title:
                const Text('Personal Information'),
            trailing:
                const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          ListTile(
            leading:
                const Icon(Icons.security),
            title: const Text('Security'),
            trailing:
                const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          ListTile(
            leading:
                const Icon(Icons.notifications),
            title: const Text('Notifications'),
            trailing:
                const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          ListTile(
            leading:
                const Icon(Icons.help_outline),
            title:
                const Text('Help & Support'),
            trailing:
                const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          ListTile(
            leading:
                const Icon(Icons.info_outline),
            title:
                const Text('About My Wallet'),
            trailing:
                const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class TransactionData {
  final String title;
  final String subtitle;
  final double amount;
  final String date;
  final IconData icon;

  TransactionData({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.icon,
  });
}