import 'package:flutter/material.dart';

class EmployeesScreen extends StatelessWidget {
  const EmployeesScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الموظفون والعمولات')),
    body: ListView(padding: const EdgeInsets.all(16), children: const [
      Card(child: ListTile(leading: Icon(Icons.badge, color: Color(0xFF078CCB)), title: Text('إدارة الموظفين'), subtitle: Text('ربط الموظف بأكثر من منطقة وتحديد دوره في كل منطقة.'))),
      Card(child: ListTile(leading: Icon(Icons.percent), title: Text('توزيع العمولات'), subtitle: Text('اختيار موظفي التعبئة والتحصيل والماطور والتوزيع لكل فاتورة.'))),
      Card(child: ListTile(leading: Icon(Icons.lock_outline), title: Text('الصلاحيات'), subtitle: Text('مدير، إدخال وتعديل، أو قراءة فقط بحسب المنطقة.'))),
      Padding(padding: EdgeInsets.all(12), child: Text('تُحفظ العمولة المحددة لكل موظف مع الفاتورة ولا تتغير بتعديل القواعد لاحقاً.', textAlign: TextAlign.center)),
    ]),
  );
}
