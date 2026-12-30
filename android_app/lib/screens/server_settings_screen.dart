import 'package:flutter/material.dart';
import '../services/app_config.dart';

class ServerSettingsScreen extends StatefulWidget {
  const ServerSettingsScreen({super.key});
  @override
  State<ServerSettingsScreen> createState() => _ServerSettingsScreenState();
}

class _ServerSettingsScreenState extends State<ServerSettingsScreen> {
  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    AppConfig.getBaseUrl().then((value) {
      if (mounted) setState(() => controller.text = value);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('إعدادات الخادم')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('أدخل رابط API المنشور باستخدام HTTPS.'),
      const SizedBox(height: 12),
      TextField(controller: controller,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(labelText: 'رابط الخادم',
          hintText: 'https://api.example.com')),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: () async {
          final value = controller.text.trim();
          if (!value.startsWith('https://')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('يجب أن يبدأ الرابط بـ https://')));
            return;
          }
          await AppConfig.setBaseUrl(value);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حفظ عنوان الخادم')));
        },
        child: const Text('حفظ'),
      ),
      const SizedBox(height: 10),
      const Text('لن يعمل تسجيل الدخول حتى يتم نشر الخادم وإدخال عنوانه هنا.',
        style: TextStyle(color: Colors.black54)),
    ]),
  );
}
