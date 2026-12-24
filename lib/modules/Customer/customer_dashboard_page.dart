
import 'package:flutter/material.dart';

class CustomerDashboardPage extends StatefulWidget {
  const CustomerDashboardPage({super.key});

  @override
  State<CustomerDashboardPage> createState() =>
      _CustomerDashboardPageState();
}

class _CustomerDashboardPageState extends State<CustomerDashboardPage> {
  final Color backgroundColor = const Color(0xFFF5F7FB);
  final Color primaryColor = const Color(0xFF2563EB);

  final List<Map<String, dynamic>> recentOrders = [
    {
      'number': 'ORD-001',
      'product': 'Wireless Headphones',
      'date': '12/12/2026',
      'amount': 85000,
      'status': 'Completed',
    },
    {
      'number': 'ORD-002',
      'product': 'Smart Watch',
      'date': '13/12/2026',
      'amount': 120000,
      'status': 'Pending',
    },
    {
      'number': 'ORD-003',
      'product': 'Running Shoes',
      'date': '14/12/2026',
      'amount': 65000,
      'status': 'Processing',
    },
    {
      'number': 'ORD-004',
      'product': 'Bluetooth Speaker',
      'date': '15/12/2026',
      'amount': 95000,
      'status': 'Completed',
    },
  ];

  // Temporary cart state.
  // Connect with the actual Cart module later.
  int cartCount = 0;
  int cartTotal = 0;

  String formatMoney(int amount) {
    final value = amount.toString();
    final result = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      result.write(value[i]);

      final remaining = value.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        result.write(',');
      }
    }

    return 'MMK ${result.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildWelcome(),
              const SizedBox(height: 24),
              _buildSummaryCards(),
              const SizedBox(height: 32),
              _buildRecentOrders(),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // HEADER
  // =====================================================

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Customer Dashboard',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172033),
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Manage your shopping activities',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
        Stack(
          children: [
            IconButton(
              onPressed: showCartDialog,
              icon: const Icon(
                Icons.shopping_cart_outlined,
                size: 28,
              ),
            ),
            if (cartCount > 0)
              Positioned(
                right: 5,
                top: 3,
                child: CircleAvatar(
                  radius: 9,
                  backgroundColor: Colors.red,
                  child: Text(
                    '$cartCount',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // =====================================================
  // WELCOME SECTION
  // =====================================================

  Widget _buildWelcome() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2563EB),
            Color(0xFF4F46E5),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome Back!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Discover products and manage your orders easily.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SUMMARY CARDS
  // =====================================================

  Widget _buildSummaryCards() {
    final cards = [
      {
        'title': 'Total Orders',
        'value': '12',
        'icon': Icons.shopping_bag_outlined,
        'color': const Color(0xFF2563EB),
      },
      {
        'title': 'Total Spent',
        'value': '450K',
        'icon': Icons.account_balance_wallet_outlined,
        'color': const Color(0xFF16A34A),
      },
      {
        'title': 'Cart Items',
        'value': '$cartCount',
        'icon': Icons.shopping_cart_outlined,
        'color': const Color(0xFFF59E0B),
      },
      {
        'title': 'Products',
        'value': '24',
        'icon': Icons.inventory_2_outlined,
        'color': const Color(0xFF9333EA),
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount =
            constraints.maxWidth > 900 ? 4 : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 115,
          ),
          itemBuilder: (context, index) {
            final card = cards[index];
            final color = card['color'] as Color;

            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      card['icon'] as IconData,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card['title'] as String,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          card['value'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 21,
                            color: Color(0xFF172033),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // =====================================================
  // RECENT ORDERS
  // =====================================================

  Widget _buildRecentOrders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Recent Orders',
          'Your latest purchases',
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFEAEDF2),
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(
                const Color(0xFFF8FAFC),
              ),
              columns: const [
                DataColumn(label: Text('Order ID')),
                DataColumn(label: Text('Product')),
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Amount')),
                DataColumn(label: Text('Status')),
              ],
              rows: recentOrders.map((order) {
                return DataRow(
                  cells: [
                    DataCell(Text(order['number'])),
                    DataCell(Text(order['product'])),
                    DataCell(Text(order['date'])),
                    DataCell(
                      Text(formatMoney(order['amount'])),
                    ),
                    DataCell(
                      _statusBadge(order['status']),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // =====================================================
  // SECTION TITLE
  // =====================================================

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172033),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // ORDER STATUS
  // =====================================================

  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'Completed':
        color = Colors.green;
        break;
      case 'Pending':
        color = Colors.orange;
        break;
      default:
        color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // =====================================================
  // CART DIALOG
  // =====================================================

  void showCartDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Shopping Cart'),
          content: SizedBox(
            width: 350,
            child: cartCount == 0
                ? const Text('Your cart is empty.')
                : Text(
                    'Total Items: $cartCount\n'
                    'Total: ${formatMoney(cartTotal)}',
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
