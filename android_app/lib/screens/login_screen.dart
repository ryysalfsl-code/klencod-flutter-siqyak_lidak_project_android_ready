import 'package:flutter/material.dart';
import '../app.dart';
import '../services/auth_service.dart';
import 'server_settings_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;
  bool loading = false;

  @override
  void dispose() {
    phone.dispose();
    password.dispose();
    super.dispose();
  }


  Future<void> signIn() async {
    if (phone.text.trim().isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل رقم الهاتف وكلمة المرور')));
      return;
    }
    setState(() => loading = true);
    try {
      await AuthService().login(phone: phone.text, password: password.text);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(color: Color(0x12092B63), blurRadius: 24, offset: Offset(0, 8))
                      ],
                    ),
                    child: Image.asset('assets/images/logo.png', height: 190, fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 22),
                  const Text('سقياك لدارك للمياه',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: SiqyakApp.navy)),
                  const SizedBox(height: 7),
                  const Text('مشروع مياه نقية ... لحياة أفضل',
                    style: TextStyle(color: Color(0xFF718096), fontSize: 14)),
                  const SizedBox(height: 34),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('تسجيل الدخول',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: SiqyakApp.navy)),
                          const SizedBox(height: 18),
                          TextField(
                            controller: phone,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'رقم الهاتف',
                              prefixIcon: Icon(Icons.phone_iphone),
                            ),
                          ),
                          const SizedBox(height: 13),
                          TextField(
                            controller: password,
                            obscureText: obscure,
                            decoration: InputDecoration(
                              labelText: 'كلمة المرور',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => obscure = !obscure),
                                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: loading ? null : signIn,
                            style: FilledButton.styleFrom(
                              backgroundColor: SiqyakApp.blue,
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: loading
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('دخول إلى التطبيق', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ServerSettingsScreen())),
                    icon: const Icon(Icons.cloud_outlined),
                    label: const Text('إعداد عنوان الخادم السحابي'),
                  ),
                  const Text('يلزم نشر الخادم وإدخال عنوانه قبل تسجيل الدخول',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF8A98A8), fontSize: 11)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
