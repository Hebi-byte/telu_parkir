import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const _registerRed = Color(0xFFC51B20);
const _registerInk = Color(0xFF172033);
const _registerMuted = Color(0xFF536783);
const _registerLine = Color(0xFFE8EDF3);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _nim = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _name.dispose();
    _nim.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pendaftaran berhasil. Silakan masuk.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 28,
                      decoration: BoxDecoration(
                        color: _registerRed,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Daftar akun',
                      style: TextStyle(
                        color: _registerInk,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Buat akun Tel-U Parkir',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _registerInk,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Lengkapi data diri untuk mengakses layanan parkir kampus.',
                  style: TextStyle(
                    color: _registerMuted,
                    height: 1.45,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                _field(
                  'Nama lengkap',
                  _name,
                  Icons.person_outline,
                  validator: (value) =>
                      value!.trim().isEmpty ? 'Nama lengkap wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                _field(
                  'ID Kampus',
                  _nim,
                  Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value!.trim().isEmpty ? 'ID Kampus wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                _field(
                  'Email kampus',
                  _email,
                  Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    final email = value!.trim();
                    if (!email.contains('@')) {
                      return 'Masukkan email yang valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _passwordField(
                  'Kata sandi',
                  _password,
                  _obscurePassword,
                  () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                const SizedBox(height: 14),
                _passwordField(
                  'Konfirmasi kata sandi',
                  _confirmPassword,
                  _obscureConfirmation,
                  () => setState(
                    () => _obscureConfirmation = !_obscureConfirmation,
                  ),
                  validator: (value) => value != _password.text
                      ? 'Konfirmasi kata sandi tidak sama'
                      : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _registerRed,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Daftar sekarang',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Sudah punya akun? Masuk',
                      style: TextStyle(
                        color: _registerRed,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _header() => Column(
    children: [
      Row(
        children: [
          SvgPicture.asset(
            'assets/login/full_Logo.svg',
            width: 150,
            semanticsLabel: 'Logo Tel-U Parkir',
          ),
          const Spacer(),
        ],
      ),
      const Padding(
        padding: EdgeInsets.only(top: 14),
        child: Divider(height: 1, color: _registerLine),
      ),
    ],
  );

  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: _registerInk,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 7),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: _input(label, icon),
        validator: validator,
      ),
    ],
  );

  Widget _passwordField(
    String label,
    TextEditingController controller,
    bool obscure,
    VoidCallback toggle, {
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: _registerInk,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 7),
      TextFormField(
        controller: controller,
        obscureText: obscure,
        decoration: _input(label, Icons.lock_outline).copyWith(
          suffixIcon: IconButton(
            onPressed: toggle,
            icon: Icon(
              obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
        ),
        validator:
            validator ??
            (value) => (value?.length ?? 0) < 6
                ? 'Kata sandi minimal 6 karakter'
                : null,
      ),
    ],
  );

  InputDecoration _input(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF8A9AAF), fontSize: 13),
    prefixIcon: Icon(icon, color: _registerMuted, size: 19),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: Color(0xFFC7D3E3)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: _registerRed, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: _registerRed),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: _registerRed, width: 1.4),
    ),
  );
}
