import 'package:flutter/material.dart';
import '../app.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;
  final pages = const [
    DashboardPage(),
    CustomersPage(),
    MetersPage(),
    InvoicesPage(),
    EmployeesPage(),
  ];

  final titles = const ['الرئيسية', 'العملاء', 'العدادات', 'الفواتير', 'الموظفون'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Image.asset('assets/images/logo.png', height: 42, width: 42, fit: BoxFit.cover),
          const SizedBox(width: 9),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('سقياك لدارك', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
            Text(titles[selected], style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
          ]),
        ]),
        actions: [
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () => _message('الإشعارات ستظهر هنا بعد ربط خدمة الإشعارات'),
            icon: const Badge(label: Text('2'), child: Icon(Icons.notifications_none_rounded)),
          ),
          IconButton(
            tooltip: 'المزامنة',
            onPressed: () => _message('سيتم تنفيذ المزامنة عند ربط الخادم'),
            icon: const Icon(Icons.sync_rounded),
          ),
        ],
      ),
      body: IndexedStack(index: selected, children: pages),
      floatingActionButton: selected == 0
        ? FloatingActionButton.extended(
            onPressed: () => setState(() => selected = 3),
            backgroundColor: SiqyakApp.blue,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.receipt_long),
            label: const Text('فاتورة جديدة'),
          )
        : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (i) => setState(() => selected = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'العملاء'),
          NavigationDestination(icon: Icon(Icons.speed_outlined), selectedIcon: Icon(Icons.speed), label: 'العدادات'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'الفواتير'),
          NavigationDestination(icon: Icon(Icons.badge_outlined), selectedIcon: Icon(Icons.badge), label: 'الموظفون'),
        ],
      ),
    );
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF087FC1), Color(0xFF092B63)],
              begin: Alignment.topRight, end: Alignment.bottomLeft,
            ),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مرحباً بك 👋', style: TextStyle(color: Colors.white70, fontSize: 14)),
            SizedBox(height: 7),
            Text('إدارة مشروع المياه\nبكل سهولة ووضوح',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 23, height: 1.45)),
            SizedBox(height: 16),
            Row(children: [
              Icon(Icons.cloud_done_outlined, color: Colors.white, size: 18),
              SizedBox(width: 6),
              Text('جاهز للعمل المحلي والمزامنة السحابية', style: TextStyle(color: Colors.white, fontSize: 11)),
            ]),
          ]),
        ),
        const SizedBox(height: 18),
        const SectionTitle('ملخص اليوم'),
        const SizedBox(height: 10),
        const GridViewStats(),
        const SizedBox(height: 20),
        const SectionTitle('الخدمات الرئيسية'),
        const SizedBox(height: 10),
        const Wrap(spacing: 10, runSpacing: 10, children: [
          ServiceTile(icon: Icons.person_add_alt_1, label: 'إضافة عميل', color: Color(0xFF0B91C9)),
          ServiceTile(icon: Icons.speed, label: 'تسجيل قراءة', color: Color(0xFF0C9B83)),
          ServiceTile(icon: Icons.receipt_long, label: 'إصدار فاتورة', color: Color(0xFF5969C8)),
          ServiceTile(icon: Icons.payments_outlined, label: 'تسجيل تحصيل', color: Color(0xFFE19A36)),
          ServiceTile(icon: Icons.groups_2_outlined, label: 'إدارة الموظفين', color: Color(0xFF7C5CC4)),
          ServiceTile(icon: Icons.assessment_outlined, label: 'التقارير', color: Color(0xFF299A70)),
        ]),
        const SizedBox(height: 20),
        const SectionTitle('آخر النشاطات'),
        const SizedBox(height: 8),
        const ActivityTile(icon: Icons.receipt, title: 'لا توجد فواتير مسجلة بعد', subtitle: 'ستظهر أحدث الفواتير هنا'),
        const ActivityTile(icon: Icons.notifications_active_outlined, title: 'مركز الإشعارات', subtitle: 'تنبيهات الفواتير والعمولات والمزامنة'),
      ],
    );
  }
}

class GridViewStats extends StatelessWidget {
  const GridViewStats({super.key});
  @override
  Widget build(BuildContext context) => const GridView(
    shrinkWrap: true,
    physics: NeverScrollableScrollPhysics(),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.65,
    ),
    children: [
      StatCard(title: 'العملاء', value: '0', icon: Icons.people_alt_outlined, tint: Color(0xFF0B91C9)),
      StatCard(title: 'الفواتير اليوم', value: '0', icon: Icons.receipt_long, tint: Color(0xFF5969C8)),
      StatCard(title: 'إجمالي التحصيل', value: '0 ر.ي', icon: Icons.account_balance_wallet_outlined, tint: Color(0xFF0C9B83)),
      StatCard(title: 'عمولات مستحقة', value: '0 ر.ي', icon: Icons.payments_outlined, tint: Color(0xFFE19A36)),
    ],
  );
}

class StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color tint;
  const StatCard({super.key, required this.title, required this.value, required this.icon, required this.tint});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          CircleAvatar(radius: 15, backgroundColor: tint.withOpacity(.12), child: Icon(icon, color: tint, size: 17)),
          const SizedBox(width: 7),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 11, color: Colors.blueGrey))),
        ]),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: SiqyakApp.navy)),
      ]),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: SiqyakApp.navy));
}

class ServiceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const ServiceTile({super.key, required this.icon, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: (MediaQuery.sizeOf(context).width - 52) / 3,
    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFE7EEF5))),
    child: Column(children: [
      CircleAvatar(backgroundColor: color.withOpacity(.12), child: Icon(icon, color: color)),
      const SizedBox(height: 8),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
    ]),
  );
}

class ActivityTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const ActivityTile({super.key, required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(backgroundColor: const Color(0xFFEAF5FB), child: Icon(icon, color: SiqyakApp.blue)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
    ),
  );
}

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});
  @override
  Widget build(BuildContext context) => const PlaceholderPage(
    icon: Icons.people_alt_outlined, title: 'إدارة العملاء',
    description: 'إضافة العملاء وربط كل عميل بمنطقته وعداداته، وعرض رصيده وكشف حسابه.',
    action: 'إضافة عميل',
  );
}
class MetersPage extends StatelessWidget {
  const MetersPage({super.key});
  @override
  Widget build(BuildContext context) => const PlaceholderPage(
    icon: Icons.speed, title: 'العدادات والقراءات',
    description: 'تسجيل القراءة السابقة والحالية وحساب الاستهلاك باللتر تلقائياً.',
    action: 'تسجيل قراءة',
  );
}
class InvoicesPage extends StatelessWidget {
  const InvoicesPage({super.key});
  @override
  Widget build(BuildContext context) => const PlaceholderPage(
    icon: Icons.receipt_long, title: 'الفواتير',
    description: 'إنشاء فاتورة من قراءة العداد، وتحديد الموظفين وعمولة كل موظف.',
    action: 'إنشاء فاتورة',
  );
}
class EmployeesPage extends StatelessWidget {
  const EmployeesPage({super.key});
  @override
  Widget build(BuildContext context) => const PlaceholderPage(
    icon: Icons.badge_outlined, title: 'الموظفون والعمولات',
    description: 'ربط الموظف بأكثر من منطقة وتحديد دوره وصلاحياته وعمولته.',
    action: 'إضافة موظف',
  );
}

class PlaceholderPage extends StatelessWidget {
  final IconData icon;
  final String title, description, action;
  const PlaceholderPage({super.key, required this.icon, required this.title, required this.description, required this.action});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(radius: 34, backgroundColor: const Color(0xFFE7F5FC), child: Icon(icon, size: 34, color: SiqyakApp.blue)),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: SiqyakApp.navy)),
            const SizedBox(height: 8),
            Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.blueGrey, height: 1.6)),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('سيتم تفعيل هذه الشاشة في المرحلة البرمجية التالية')),
              ),
              icon: const Icon(Icons.add),
              label: Text(action),
            ),
          ]),
        ),
      ),
    ),
  );
}
