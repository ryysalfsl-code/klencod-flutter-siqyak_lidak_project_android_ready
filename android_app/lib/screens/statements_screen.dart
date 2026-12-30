import 'package:flutter/material.dart';

class StatementsScreen extends StatelessWidget {
  const StatementsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('كشوف الحسابات')),
    body: ListView(padding: const EdgeInsets.all(16), children: const [
      Card(child: ListTile(leading: Icon(Icons.person_outline), title: Text('كشف حساب العميل'), subtitle: Text('الفواتير والمدفوعات والرصيد المتبقي.'))),
      Card(child: ListTile(leading: Icon(Icons.account_balance_wallet_outlined), title: Text('كشف حساب الموظف'), subtitle: Text('العمولات المستحقة والمصروفة والمتبقية.'))),
      Card(child: ListTile(leading: Icon(Icons.file_download_outlined), title: Text('تصدير وطباعة'), subtitle: Text('تجهيز PDF ومشاركة الكشف عبر واتساب.'))),
      Padding(padding: EdgeInsets.all(12), child: Text('ستُعرض الأرصدة والحركات الفعلية بعد ربط واجهات API.', textAlign: TextAlign.center)),
    ]),
  );
}
