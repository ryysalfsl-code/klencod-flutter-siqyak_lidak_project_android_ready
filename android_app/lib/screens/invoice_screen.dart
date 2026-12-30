import 'package:flutter/material.dart';

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key});
  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  final previous = TextEditingController(text: '0');
  final current = TextEditingController();
  final price = TextEditingController(text: '10');
  final discount = TextEditingController(text: '0');
  String customer = 'اختر العميل';
  double get liters => (double.tryParse(current.text) ?? 0) - (double.tryParse(previous.text) ?? 0);
  double get total => (liters > 0 ? liters : 0) * (double.tryParse(price.text) ?? 0) - (double.tryParse(discount.text) ?? 0);

  @override
  void dispose() { previous.dispose(); current.dispose(); price.dispose(); discount.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('إصدار فاتورة')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('بيانات الفاتورة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: customer, decoration: const InputDecoration(labelText: 'العميل'), items: ['اختر العميل','عميل تجريبي'].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(), onChanged: (v) => setState(() => customer = v!)),
      const SizedBox(height: 10),
      TextField(controller: previous, readOnly: true, decoration: const InputDecoration(labelText: 'القراءة السابقة')),
      const SizedBox(height: 10),
      TextField(controller: current, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'القراءة الحالية'), onChanged: (_) => setState(() {})),
      const SizedBox(height: 10),
      TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر اللتر حسب المنطقة'), onChanged: (_) => setState(() {})),
      const SizedBox(height: 10),
      TextField(controller: discount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الخصم'), onChanged: (_) => setState(() {})),
      const SizedBox(height: 16),
      Card(color: const Color(0xFFE4F5FC), child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        _line('الاستهلاك', '${liters > 0 ? liters.toStringAsFixed(2) : '0'} لتر'),
        _line('الإجمالي', '${total > 0 ? total.toStringAsFixed(2) : '0'} ريال', bold: true),
      ]))),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هذه معاينة واجهة. ربط الحفظ بالخادم والمزامنة يأتي في مرحلة التكامل.'))), icon: const Icon(Icons.save), label: const Text('معاينة وحفظ الفاتورة')),
      const SizedBox(height: 8),
      const Text('ملاحظة: هذه الشاشة تجريبية؛ السعر والقراءات ستُجلب من قاعدة البيانات عند الربط.', style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );

  Widget _line(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label),
      Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 18 : 14)),
    ]),
  );
}
