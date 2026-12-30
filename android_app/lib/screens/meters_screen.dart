import 'package:flutter/material.dart';

class MetersScreen extends StatelessWidget {
  const MetersScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('العدادات والقراءات')),
    body: ListView(padding: const EdgeInsets.all(16), children: const [
      Card(child: ListTile(leading: Icon(Icons.speed, color: Color(0xFF078CCB)), title: Text('إدارة العدادات'), subtitle: Text('ربط العداد بالعميل والمنطقة وحفظ آخر قراءة.'))),
      Card(child: ListTile(leading: Icon(Icons.history), title: Text('سجل القراءات'), subtitle: Text('مراجعة القراءات السابقة والفواتير المرتبطة بها.'))),
      Padding(padding: EdgeInsets.all(12), child: Text('سيتم تفعيل إضافة وتعديل العدادات وربطها بقاعدة البيانات في مرحلة التكامل.', textAlign: TextAlign.center)),
    ]),
  );
}
