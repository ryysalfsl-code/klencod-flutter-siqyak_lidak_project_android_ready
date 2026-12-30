import 'package:flutter/material.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  String area = 'المنطقة الأولى';
  final List<Map<String, String>> customers = [];

  @override
  void dispose() { name.dispose(); phone.dispose(); super.dispose(); }

  void addCustomer() {
    if (name.text.trim().isEmpty) return;
    setState(() => customers.add({'name': name.text.trim(), 'phone': phone.text.trim(), 'area': area}));
    name.clear(); phone.clear(); Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('إدارة العملاء')),
    floatingActionButton: FloatingActionButton.extended(onPressed: showAdd, icon: const Icon(Icons.person_add), label: const Text('إضافة عميل')),
    body: customers.isEmpty
      ? const Center(child: Text('لا يوجد عملاء بعد\nاضغط «إضافة عميل» للبدء', textAlign: TextAlign.center))
      : ListView.builder(padding: const EdgeInsets.all(12), itemCount: customers.length, itemBuilder: (_, i) {
          final c = customers[i];
          return Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.person)), title: Text(c['name']!), subtitle: Text('${c['phone']} • ${c['area']}')));
        }),
  );

  void showAdd() => showModalBottomSheet(
    context: context, isScrollControlled: true, builder: (ctx) => Padding(
      padding: EdgeInsets.only(left: 18, right: 18, top: 22, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('عميل جديد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 14),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم العميل')),
        const SizedBox(height: 10),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: area, decoration: const InputDecoration(labelText: 'المنطقة'), items: ['المنطقة الأولى','المنطقة الثانية'].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(), onChanged: (v) => setState(() => area = v!)),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: addCustomer, child: const Text('حفظ العميل'))),
      ]),
    ),
  );
}
