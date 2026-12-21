import 'package:flutter/material.dart';

import '../../components/app_header.dart';
import '../../components/dashboard_card.dart';

class ProfileSection extends StatefulWidget {
  const ProfileSection({super.key});

  @override
  State<ProfileSection> createState() => _ProfileSectionState();
}

class _ProfileSectionState extends State<ProfileSection> {
  static const red = Color(0xFFB7192B);
  static const inkColor = Color(0xFF292323);
  static const mutedColor = Color(0xFF765F5C);
  bool notificationsEnabled = true;
  String vehicleName = 'Honda Vario 160 CBS';
  String vehicleColor = 'Matte Black';
  String vehiclePlate = '4521 TLU';
  String vehicleType = 'RODA DUA';

  void _openAddVehicleForm() => _showVehicleForm();

  void _openEditVehicleForm() => _showVehicleForm(
    initialName: vehicleName,
    initialColor: vehicleColor,
    initialPlate: vehiclePlate,
    initialType: vehicleType,
  );

  void _showVehicleForm({
    String? initialName,
    String? initialColor,
    String? initialPlate,
    String? initialType,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => _AddVehicleSheet(
        isEdit: initialName != null,
        initialName: initialName,
        initialColor: initialColor,
        initialPlate: initialPlate,
        initialType: initialType,
        onSaved: (name, color, plate, type) {
          setState(() {
            vehicleName = name;
            vehicleColor = color;
            vehiclePlate = plate;
            vehicleType = type;
          });
        },
      ),
    );
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: inkColor,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Kelola akun, kendaraan, dan preferensi kamu.',
                  style: TextStyle(fontSize: 12, color: mutedColor),
                ),
                const SizedBox(height: 18),
                _profileCard(),
                const SizedBox(height: 18),
                _statusCard(),
                const SizedBox(height: 24),
                SectionHeading(
                  title: 'Kendaraan Saya (1 Terdaftar)',
                  trailing: '+ Tambah',
                  onTrailingTap: _openAddVehicleForm,
                ),
                const SizedBox(height: 10),
                _vehicleCard(),
                const SizedBox(height: 18),
                _logCard(),
                const SizedBox(height: 25),
                const Text(
                  'PREFERENSI & LAYANAN',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: .4,
                    color: mutedColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                _preferencesCard(),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () =>
                        _message('Konfirmasi keluar akun diperlukan.'),
                    icon: const Icon(Icons.logout_rounded, size: 17),
                    label: const Text(
                      'Keluar dari Akun Tel-U',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFFFE6E7),
                      foregroundColor: red,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    'Tel-U Parkir Mobile v2.4.1 • Unit Logistik & Keamanan Telkom University',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9,
                      height: 1.4,
                      color: mutedColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileCard() {
    return WhiteCard(
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: Color(0xFFE2C3B9),
                    child: Text(
                      'AR',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: red,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: const Color(0xFF25A35C),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alifia Rahma',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: inkColor,
                      ),
                    ),
                    SizedBox(height: 5),
                    SmallPill(
                      'Mahasiswa Aktif',
                      background: red,
                      foreground: Colors.white,
                    ),
                    SizedBox(height: 7),
                    Text(
                      'NIM: 1301213045',
                      style: TextStyle(fontSize: 11, color: mutedColor),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'S1 Informatika • Fakultas Informatika',
                      style: TextStyle(fontSize: 10, color: mutedColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => _message('Email berhasil disalin.'),
            borderRadius: BorderRadius.circular(9),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F0EF),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Row(
                children: [
                  Icon(Icons.mail_outline, color: red, size: 17),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'alifiarahma@student.telkomuniversity.ac.id',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: inkColor),
                    ),
                  ),
                  Icon(Icons.copy_outlined, color: mutedColor, size: 15),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard() {
    return WhiteCard(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: red, size: 19),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Status Pelanggaran',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: inkColor,
                  ),
                ),
              ),
              const SmallPill(
                '⚠ Peringatan Ringan',
                background: Color(0xFFFFE2E3),
                foreground: red,
              ),
            ],
          ),
          const SizedBox(height: 19),
          Row(
            children: [
              const Text(
                '4',
                style: TextStyle(
                  fontSize: 39,
                  height: 1,
                  color: red,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 19),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(
                    value: .25,
                    minHeight: 8,
                    color: red,
                    backgroundColor: Color(0xFFEAE4E2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F8E8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: Color(0xFF28A45D),
                  child: Icon(
                    Icons.arrow_upward,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reward Disiplin Parkir',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF087A35),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        '18 hari lagi menuju bonus pengurangan -10 poin.',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF43845A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vehicleCard() {
    return WhiteCard(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.two_wheeler_rounded, color: red, size: 25),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicleName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: inkColor,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'Warna: $vehicleColor',
                          style: TextStyle(fontSize: 10, color: mutedColor),
                        ),
                        SizedBox(width: 8),
                        SmallPill(
                          '✓ Terverifikasi',
                          background: Color(0xFFE0F8E8),
                          foreground: Color(0xFF188A4B),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F0EF),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                const Icon(Icons.badge_outlined, color: mutedColor, size: 17),
                const SizedBox(width: 8),
                const Text(
                  'D',
                  style: TextStyle(color: red, fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 8),
                Text(
                  vehiclePlate,
                  style: const TextStyle(
                    fontSize: 16,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w900,
                    color: inkColor,
                  ),
                ),
                const Spacer(),
                SmallPill(
                  vehicleType,
                  background: const Color(0xFFE7E0DE),
                  foreground: mutedColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: _openEditVehicleForm,
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: const Text(
                'Edit',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
              ),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFF4F0EF),
                foregroundColor: red,
                padding: const EdgeInsets.symmetric(vertical: 9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _logCard() {
    return WhiteCard(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, color: red, size: 20),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Riwayat & Mutasi Poin',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: inkColor,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _message('Semua log poin dibuka.'),
                style: TextButton.styleFrom(
                  foregroundColor: red,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                ),
                child: const Text(
                  'Semua Log',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          _logRow(
            '+4',
            'Menghalangi Akses GKU',
            '#RPT-8821 • Saptu Budi',
            '24 Mar 2025',
            false,
          ),
          _logRow(
            '-10',
            'Bonus Disiplin Bulanan',
            'Sistem Otomatis • Saldo: 0 Poin',
            '01 Feb 2025',
            true,
          ),
          _logRow(
            '+3',
            'Parkir di Luar Marka',
            '#RPT-7410 • Zona Parkir FIT',
            '15 Jan 2025',
            false,
          ),
        ],
      ),
    );
  }

  Widget _logRow(
    String point,
    String title,
    String subtitle,
    String date,
    bool green,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F3F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: green ? const Color(0xFFDFF8E8) : const Color(0xFFFFE0E2),
              shape: BoxShape.circle,
            ),
            child: Text(
              point,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: green ? const Color(0xFF188A4B) : red,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: green ? const Color(0xFF188A4B) : inkColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 9, color: mutedColor),
                ),
              ],
            ),
          ),
          Text(date, style: const TextStyle(fontSize: 9, color: mutedColor)),
        ],
      ),
    );
  }

  Widget _preferencesCard() {
    return WhiteCard(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          _preferenceRow(
            Icons.notifications_none_rounded,
            'Notifikasi Pelanggaran & Kehilangan',
            'Push notif & pembaruan status',
            trailing: Switch(
              value: notificationsEnabled,
              onChanged: (value) =>
                  setState(() => notificationsEnabled = value),
              activeColor: red,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          _preferenceRow(
            Icons.gavel_rounded,
            'Ajukan Keberatan Pelanggaran',
            'Banding bukti foto',
            onTap: () => _message('Halaman keberatan dibuka.'),
          ),
          _preferenceRow(
            Icons.menu_book_outlined,
            'Bantuan & Aturan Parkir Kampus',
            'Panduan zonasi, jam operasional, SOP',
            onTap: () => _message('Panduan parkir dibuka.'),
          ),
        ],
      ),
    );
  }

  Widget _preferenceRow(
    IconData icon,
    String title,
    String subtitle, {
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF3EFEE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: mutedColor, size: 17),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: inkColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 9, color: mutedColor),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: mutedColor,
                  size: 19,
                ),
          ],
        ),
      ),
    );
  }
}

class _AddVehicleSheet extends StatefulWidget {
  final bool isEdit;
  final String? initialName;
  final String? initialColor;
  final String? initialPlate;
  final String? initialType;
  final void Function(String name, String color, String plate, String type)
  onSaved;

  const _AddVehicleSheet({
    required this.onSaved,
    this.isEdit = false,
    this.initialName,
    this.initialColor,
    this.initialPlate,
    this.initialType,
  });

  @override
  State<_AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends State<_AddVehicleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _color = TextEditingController();
  final _plate = TextEditingController();
  String _type = '';

  @override
  void initState() {
    super.initState();
    _name.text = widget.initialName ?? '';
    _color.text = widget.initialColor ?? '';
    _plate.text = widget.initialPlate ?? '';
    _type = widget.initialType ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _color.dispose();
    _plate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        22,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isEdit ? 'Edit Kendaraan' : 'Buat Kendaraan',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Isi data kendaraan yang akan didaftarkan.',
                style: TextStyle(fontSize: 12, color: Color(0xFF765F5C)),
              ),
              const SizedBox(height: 18),
              _field(
                _name,
                'Nama / model kendaraan',
                'Contoh: Honda Vario 160',
              ),
              const SizedBox(height: 12),
              _field(_color, 'Warna kendaraan', 'Contoh: Matte Black'),
              const SizedBox(height: 12),
              _field(
                _plate,
                'Plat nomor',
                'Contoh: D 4521 TLU',
                capitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 12),
              const Text(
                'Jenis kendaraan',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: _typeButton('RODA DUA', Icons.two_wheeler_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _typeButton(
                      'RODA EMPAT',
                      Icons.directions_car_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB7192B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Text(
                    widget.isEdit ? 'Simpan Perubahan' : 'Simpan Kendaraan',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    String hint, {
    TextCapitalization capitalization = TextCapitalization.words,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 7),
      TextFormField(
        controller: controller,
        textCapitalization: capitalization,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9A8580)),
          filled: true,
          fillColor: const Color(0xFFF5F1F0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? '$label wajib diisi' : null,
      ),
    ],
  );

  Widget _typeButton(String type, IconData icon) {
    final active = _type == type;
    return GestureDetector(
      onTap: () => setState(() => _type = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFFFE8E8) : const Color(0xFFF5F1F0),
          border: Border.all(
            color: active ? const Color(0xFFB7192B) : Colors.transparent,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: active ? const Color(0xFFB7192B) : const Color(0xFF765F5C),
              size: 23,
            ),
            const SizedBox(height: 5),
            Text(
              type,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: active
                    ? const Color(0xFFB7192B)
                    : const Color(0xFF765F5C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_type.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jenis kendaraan terlebih dahulu.')),
      );
      return;
    }
    widget.onSaved(
      _name.text.trim(),
      _color.text.trim(),
      _plate.text.trim().toUpperCase(),
      _type,
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isEdit
              ? 'Perubahan kendaraan disimpan secara lokal.'
              : 'Kendaraan berhasil ditambahkan secara lokal.',
        ),
      ),
    );
  }
}
