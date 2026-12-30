import 'package:flutter/material.dart';
import '../widgets/feature_card.dart';
import 'customers_screen.dart';
import 'invoice_screen.dart';
import 'meters_screen.dart';
import 'employees_screen.dart';
import 'statements_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DashboardScreen(),
      const CustomersScreen(),
      const InvoiceScreen(),
      const EmployeesScreen(),
      const StatementsScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: selected, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'العملاء'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'الفواتير'),
          NavigationDestination(icon: Icon(Icons.badge_outlined), selectedIcon: Icon(Icons.badge), label: 'الموظفون'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'الكشوفات'),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () => _message(context, 'ستظهر هنا إشعارات الفواتير والعمولات.'),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF087FC1), Color(0xFF092B63)]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('مرحباً بك', style: TextStyle(color: Colors.white70)),
                      SizedBox(height: 7),
                      Text('سقياك لدارك للمياه', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 7),
                      Text('إدارة المياه والعملاء والفواتير من مكان واحد', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
                Image.asset('assets/images/logo.png', width: 82, height: 82, fit: BoxFit.contain),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('ملخص اليوم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Row(children: [
            Expanded(child: _SummaryTile(title: 'فواتير اليوم', value: '0', icon: Icons.receipt_long)),
            SizedBox(width: 10),
            Expanded(child: _SummaryTile(title: 'المبالغ المحصلة', value: '0 ر.ي', icon: Icons.payments_outlined)),
          ]),
          const SizedBox(height: 10),
          const Row(children: [
            Expanded(child: _SummaryTile(title: 'العملاء', value: '0', icon: Icons.people_alt_outlined)),
            SizedBox(width: 10),
            Expanded(child: _SummaryTile(title: 'عمولات معلقة', value: '0 ر.ي', icon: Icons.account_balance_wallet_outlined)),
          ]),
          const SizedBox(height: 20),
          const Text('العمليات السريعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.65,
            children: [
              FeatureCard(title: 'إصدار فاتورة', subtitle: 'تسجيل قراءة جديدة', icon: Icons.add_card, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InvoiceScreen()))),
              FeatureCard(title: 'إضافة عميل', subtitle: 'بيانات العميل والمنطقة', icon: Icons.person_add_alt_1, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomersScreen()))),
              FeatureCard(title: 'إدارة العدادات', subtitle: 'القراءات والعدادات', icon: Icons.speed, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MetersScreen()))),
              FeatureCard(title: 'كشف الحساب', subtitle: 'حركة العميل والموظف', icon: Icons.description_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatementsScreen()))),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_done_outlined, color: Color(0xFF078CCB)),
              title: const Text('حالة المزامنة'),
              subtitle: const Text('واجهة تجريبية — لم يتم ربط الخادم بعد'),
              trailing: const Chip(label: Text('تجريبي')),
            ),
          ),
        ],
      ),
    );
  }

  static void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SummaryTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _SummaryTile({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: const Color(0xFF078CCB)),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF092B63))),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
      ),
    );
  }
}
