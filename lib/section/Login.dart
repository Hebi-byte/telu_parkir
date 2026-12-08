import 'package:flutter/material.dart';

import 'main_navigation.dart';

const _red = Color(0xFFC51B20);
const _ink = Color(0xFF172033);
const _muted = Color(0xFF536783);
const _line = Color(0xFFE8EDF3);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _remember = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainNavigation()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 22),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 36,
                        maxWidth: 500,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _header(),
                            const SizedBox(height: 22),
                            const Text('PILIH PERAN',
                                style: TextStyle(
                                    color: _muted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.1)),
                            const SizedBox(height: 10),
                            _roles(),
                            const SizedBox(height: 23),
                            Row(children: [
                              Container(
                                  width: 4,
                                  height: 28,
                                  decoration: BoxDecoration(
                                      color: _red,
                                      borderRadius: BorderRadius.circular(5))),
                              const SizedBox(width: 10),
                              const Text('Login Mahasiswa',
                                  style: TextStyle(
                                      color: _ink,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800)),
                            ]),
                            const SizedBox(height: 8),
                            const Text('Selamat datang kembali!',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: _ink)),
                            const SizedBox(height: 5),
                            const Text(
                              'Masuk untuk mengelola data kendaraan, melihat informasi parkir, dan mengakses layanan parkir kampus.',
                              style: TextStyle(
                                  color: _muted, height: 1.45, fontSize: 13),
                            ),
                            const SizedBox(height: 18),
                            _fieldLabel('Email kampus'),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: _input('Email kampus', Icons.email_outlined),
                              validator: (value) {
                                final email = value?.trim() ?? '';
                                if (email.isEmpty || !email.contains('@')) {
                                  return 'Masukkan email kampus yang valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _fieldLabel('Kata sandi'),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _login(),
                              decoration: _input(
                                'Masukkan kata sandi',
                                Icons.lock_outline,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(_obscure
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined),
                                ),
                              ),
                              validator: (value) => (value?.length ?? 0) < 6
                                  ? 'Kata sandi minimal 6 karakter'
                                  : null,
                            ),
                            const SizedBox(height: 5),
                            Row(children: [
                              Checkbox.adaptive(
                                value: _remember,
                                activeColor: _red,
                                visualDensity: VisualDensity.compact,
                                onChanged: (value) => setState(
                                    () => _remember = value ?? false),
                              ),
                              const Text('Ingat saya',
                                  style: TextStyle(color: _muted, fontSize: 13)),
                              const Spacer(),
                              TextButton(
                                onPressed: () => _message(
                                    'Hubungi admin kampus untuk mengatur ulang kata sandi.'),
                                child: const Text('Lupa kata sandi?',
                                    style: TextStyle(
                                        color: _red,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13)),
                              ),
                            ]),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _red,
                                  foregroundColor: Colors.white,
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text('Masuk',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text('Belum punya akun? ',
                                      style: TextStyle(
                                          color: _muted, fontSize: 13)),
                                  GestureDetector(
                                    onTap: () => _message(
                                        'Pendaftaran akun mahasiswa belum tersedia.'),
                                    child: const Text('Daftar',
                                        style: TextStyle(
                                            color: _red,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            _securityCard(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _footer(),
              ],
            ),
          ),
        ),
      );

  Widget _header() => Column(children: [
        Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: _red, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.local_parking_rounded,
                color: Colors.white, size: 25),
          ),
          const SizedBox(width: 11),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Tel-U Parkir',
                style: TextStyle(
                    color: _red, fontSize: 18, fontWeight: FontWeight.w800)),
            Text('Telkom University',
                style: TextStyle(color: _muted, fontSize: 11)),
          ]),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                borderRadius: BorderRadius.circular(20)),
            child: const Text('Mahasiswa',
                style: TextStyle(
                    color: _red, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ]),
        const Padding(
          padding: EdgeInsets.only(top: 14),
          child: Divider(height: 1, color: _line),
        ),
      ]);

  Widget _roles() => Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
            color: const Color(0xFFF3F6FA),
            borderRadius: BorderRadius.circular(13)),
        child: Row(children: [
          _role(Icons.school_outlined, 'Mahasiswa', true),
          _role(Icons.shield_outlined, 'Admin', false),
          _role(Icons.badge_outlined, 'Satpam', false),
        ]),
      );

  Widget _role(IconData icon, String label, bool active) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active
                ? [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: .06),
                        blurRadius: 5)
                  ]
                : null,
          ),
          child: Column(children: [
            Icon(icon, size: 19, color: active ? _red : _muted),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: active ? _red : _muted,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
          ]),
        ),
      );

  Widget _fieldLabel(String text) => Text(text,
      style: const TextStyle(
          color: _ink, fontSize: 13, fontWeight: FontWeight.w700));

  InputDecoration _input(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF8A9AAF), fontSize: 13),
        prefixIcon: Icon(icon, color: _muted, size: 19),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: Color(0xFFC7D3E3))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: _red, width: 1.4)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: _red)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: _red, width: 1.4)),
      );

  Widget _securityCard() => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: const Color(0xFFFFF7F7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF5DADB))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
                color: const Color(0xFFFFE9EA),
                borderRadius: BorderRadius.circular(9)),
            child: const Icon(Icons.shield_outlined, color: _red, size: 19),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Akun kampus, akses lebih aman',
                  style: TextStyle(
                      color: _ink, fontSize: 12, fontWeight: FontWeight.w700)),
              SizedBox(height: 4),
              Text(
                  'Jaga kerahasiaan kata sandi dan jangan bagikan akunmu kepada siapa pun.',
                  style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
            ]),
          ),
        ]),
      );

  Widget _footer() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
        decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: _line))),
        child: const Column(children: [
          Text('Parkir tertib, kampus nyaman.',
              style: TextStyle(
                  color: _ink, fontSize: 11, fontWeight: FontWeight.w600)),
          SizedBox(height: 3),
          Text('© 2026 Tel-U Parkir • Telkom University',
              style: TextStyle(color: _muted, fontSize: 10)),
        ]),
      );

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
