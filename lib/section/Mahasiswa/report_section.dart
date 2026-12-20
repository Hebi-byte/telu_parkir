import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../components/app_header.dart';
import '../../components/dashboard_card.dart';

class ReportSection extends StatefulWidget {
  const ReportSection({super.key});

  @override
  State<ReportSection> createState() => _ReportSectionState();
}

class _ReportSectionState extends State<ReportSection> {
  static const red = Color(0xFFB7192B);
  static const inkColor = Color(0xFF292323);
  static const mutedColor = Color(0xFF765F5C);
  static const field = Color(0xFFF4F0EF);

  final plateController = TextEditingController();
  final noteController = TextEditingController();
  String violation = '';
  String location = 'Parkiran Motor GKU / Tokong Nanas';
  int _tab = 0; // 0: buat laporan, 1: riwayat pelaporan
  final _picker = ImagePicker();
  XFile? _temporaryPhoto;

  @override
  void dispose() {
    plateController.dispose();
    noteController.dispose();
    super.dispose();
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
                _tabs(),
                const SizedBox(height: 18),
                if (_tab == 0) _createReport() else _reportHistory(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: const Color(0xFFF4F0EF),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        _tabButton(0, Icons.add_circle_outline, 'Buat Laporan'),
        _tabButton(1, Icons.history_rounded, 'Riwayat Pelaporan'),
      ],
    ),
  );

  Widget _tabButton(int index, IconData icon, String label) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: active
                ? const [BoxShadow(color: Color(0x16000000), blurRadius: 5)]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: active ? red : mutedColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: active ? red : mutedColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _createReport() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: red, size: 25),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Buat Laporan',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: inkColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Bantu jaga ketertiban parkir Tel-U. Laporan tervalidasi akan segera ditindaklanjuti.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: mutedColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      _formCard(),
      const SizedBox(height: 12),
      const Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 16,
            color: Color(0xFF188A4B),
          ),
          SizedBox(width: 6),
          Text(
            'Identitas pelapor terenkripsi dan dirahasiakan.',
            style: TextStyle(fontSize: 10, color: mutedColor),
          ),
        ],
      ),
      const SizedBox(height: 13),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.send_rounded, size: 18),
          label: const Text(
            'Kirim Laporan',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: red,
            foregroundColor: Colors.white,
            elevation: 2,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _reportHistory() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Riwayat Pelaporan',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: inkColor,
        ),
      ),
      const SizedBox(height: 4),
      const Text(
        'Pantau status laporan parkir yang pernah lu kirim.',
        style: TextStyle(fontSize: 12, color: mutedColor),
      ),
      const SizedBox(height: 18),
      _historyItem(
        'D 3319 ZB',
        'Parkir di jalur pedestrian',
        'Hari ini, 08:15 WIB',
        'Menunggu',
        red,
      ),
      _historyItem(
        'F 2048 KLM',
        'Menghalangi akses jalan',
        '27 Mar 2026, 14:20 WIB',
        'Diproses',
        const Color(0xFFB87500),
      ),
      _historyItem(
        'D 8871 ABC',
        'Parkir tidak sesuai marka',
        '21 Mar 2026, 10:05 WIB',
        'Selesai',
        const Color(0xFF188A4B),
      ),
    ],
  );

  Widget _historyItem(
    String plate,
    String title,
    String date,
    String status,
    Color color,
  ) => GestureDetector(
    onTap: () => _showReportDetail(
      plate: plate,
      title: title,
      date: date,
      status: status,
      color: color,
    ),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: WhiteCard(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFF8C3E3E),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.two_wheeler,
                color: Colors.white,
                size: 25,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$plate  •  $title',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: inkColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    date,
                    style: const TextStyle(fontSize: 10, color: mutedColor),
                  ),
                ],
              ),
            ),
            SmallPill(
              '● $status',
              background: color.withValues(alpha: .12),
              foreground: color,
            ),
          ],
        ),
      ),
    ),
  );

  void _showReportDetail({
    required String plate,
    required String title,
    required String date,
    required String status,
    required Color color,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D0CE),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detail Laporan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: inkColor,
                    ),
                  ),
                ),
                SmallPill(
                  '● $status',
                  background: color.withValues(alpha: .12),
                  foreground: color,
                ),
              ],
            ),
            const SizedBox(height: 18),
            _detailRow(Icons.directions_car_outlined, 'Plat nomor', plate),
            _detailRow(Icons.warning_amber_rounded, 'Jenis pelanggaran', title),
            _detailRow(Icons.calendar_today_outlined, 'Waktu laporan', date),
            _detailRow(
              Icons.location_on_outlined,
              'Lokasi kejadian',
              'Parkiran Motor GKU / Tokong Nanas',
            ),
            _detailRow(
              Icons.notes_outlined,
              'Catatan',
              'Laporan sedang ditinjau oleh petugas parkir Tel-U.',
            ),
            const SizedBox(height: 8),
            const Text(
              'Ketuk di luar panel untuk menutup detail.',
              style: TextStyle(fontSize: 10, color: mutedColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: red),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 10, color: mutedColor),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: inkColor,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _formCard() {
    return WhiteCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _section(
            label: 'Plat Nomor Kendaraan',
            icon: Icons.directions_car_outlined,
            trailing: const Text(
              'Wajib',
              style: TextStyle(
                fontSize: 10,
                color: red,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Column(
              children: [
                TextField(
                  controller: plateController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.two_wheeler_rounded,
                      color: mutedColor,
                      size: 19,
                    ),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.all(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6E0DE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'RI / BDG',
                          style: TextStyle(
                            fontSize: 9,
                            color: mutedColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    filled: true,
                    fillColor: field,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Color(0xFF24A45C),
                        size: 15,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Format plat otomatis terverifikasi',
                        style: TextStyle(fontSize: 10, color: mutedColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _section(
            label: 'Jenis Pelanggaran',
            icon: Icons.warning_amber_rounded,
            trailing: TextButton.icon(
              onPressed: () =>
                  _message('Karma bertambah sesuai laporan yang tervalidasi.'),
              icon: const Icon(Icons.add_circle_outline, size: 14),
              label: const Text(
                'Karma',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
              ),
              style: TextButton.styleFrom(
                foregroundColor: red,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
              ),
            ),
            child: Column(
              children: [
                _violationRow('Parkir tidak sesuai marka', '+1 Poin'),
                _violationRow('Menghalangi akses jalan', '+4 Poin'),
                _violationRow('Parkir di area terlarang', '+7 Poin'),
              ],
            ),
          ),
          _section(
            label: 'Lokasi Kejadian',
            icon: Icons.location_on_outlined,
            child: DropdownButtonFormField<String>(
              value: location,
              items: const [
                DropdownMenuItem(
                  value: 'Parkiran Motor GKU / Tokong Nanas',
                  child: Text('Parkiran Motor GKU / Tokong Nanas'),
                ),
                DropdownMenuItem(
                  value: 'Parkiran FIT',
                  child: Text('Parkiran FIT'),
                ),
                DropdownMenuItem(
                  value: 'GKU Gate 1',
                  child: Text('GKU Gate 1'),
                ),
              ],
              onChanged: (value) =>
                  setState(() => location = value ?? location),
              decoration: InputDecoration(
                filled: true,
                fillColor: field,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
              ),
              style: const TextStyle(fontSize: 11, color: inkColor),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: mutedColor,
              ),
            ),
          ),
          _section(
            label: 'Bukti Foto',
            icon: Icons.camera_alt_outlined,
            trailing: SmallPill(
              _temporaryPhoto == null ? 'Belum ada foto' : '✓ 1 Terlampir',
              background: _temporaryPhoto == null
                  ? const Color(0xFFF4F0EF)
                  : const Color(0xFFE1F8E8),
              foreground: _temporaryPhoto == null
                  ? mutedColor
                  : const Color(0xFF188A4B),
            ),
            child: _photoPreview(),
          ),
          _section(
            label: 'Catatan Tambahan',
            icon: Icons.notes_rounded,
            trailing: const Text(
              'Opsional',
              style: TextStyle(fontSize: 10, color: mutedColor),
            ),
            child: TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                filled: true,
                fillColor: field,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              style: const TextStyle(
                fontSize: 12,
                height: 1.35,
                color: inkColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String label,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0E9E7))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: red, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: inkColor,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _violationRow(String title, String points) {
    final active = violation == title;
    return GestureDetector(
      onTap: () => setState(() => violation = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF7F2F1) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            Icon(
              active ? Icons.radio_button_checked : Icons.radio_button_off,
              color: active ? red : const Color(0xFFB5A6A3),
              size: 17,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  color: active ? red : mutedColor,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
            if (active)
              SmallPill(
                points,
                background: const Color(0xFFFFD9DC),
                foreground: red,
              )
            else
              Text(
                points,
                style: const TextStyle(fontSize: 10, color: mutedColor),
              ),
          ],
        ),
      ),
    );
  }

  Widget _photoPreview() {
    return Container(
      height: 175,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      child: Stack(
        children: [
          Positioned.fill(
            child: _temporaryPhoto == null
                ? CustomPaint(painter: _ParkingPainter())
                : Image.file(File(_temporaryPhoto!.path), fit: BoxFit.cover),
          ),
          Positioned(
            top: 10,
            left: 11,
            child: Text(
              _temporaryPhoto == null
                  ? 'Belum ada foto'
                  : 'Foto tersimpan sementara',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            right: 10,
            child: OutlinedButton.icon(
              onPressed: _takePhoto,
              icon: const Icon(Icons.camera_alt_outlined, size: 14),
              label: const Text(
                'Ganti',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: red,
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _takePhoto() async {
    var permission = await Permission.camera.status;

    if (!permission.isGranted) {
      final allowed = await _showCameraPermissionRequest();
      if (!allowed || !mounted) return;
      permission = await Permission.camera.request();
    }

    if (!permission.isGranted) {
      if (permission.isPermanentlyDenied && mounted) {
        _showPermissionSettingsDialog();
      } else {
        _message('Izin kamera ditolak.');
      }
      return;
    }

    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (!mounted || photo == null) return;
      setState(() => _temporaryPhoto = photo);
      _message('Foto tersimpan sementara di preview.');
    } catch (_) {
      _message('Kamera tidak dapat dibuka. Periksa izin kamera perangkat.');
    }
  }

  Future<bool> _showCameraPermissionRequest() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.camera_alt_outlined, color: red),
            SizedBox(width: 8),
            Text('Izin akses kamera'),
          ],
        ),
        content: const Text(
          'Tel-U Parkir membutuhkan akses kamera untuk mengambil bukti foto laporan. Foto hanya ditampilkan sementara di form ini dan belum dikirim ke database.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Izinkan kamera'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _showPermissionSettingsDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izin kamera diperlukan'),
        content: const Text(
          'Izin kamera sudah ditolak sebelumnya. Buka pengaturan aplikasi lalu aktifkan izin Kamera untuk mengambil bukti foto.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              openAppSettings();
            },
            child: const Text('Buka pengaturan'),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (plateController.text.trim().isEmpty) {
      _message('Plat nomor wajib diisi.');
      return;
    }
    if (violation.isEmpty) {
      _message('Pilih jenis pelanggaran terlebih dahulu.');
      return;
    }
    if (_temporaryPhoto == null) {
      _message('Ambil bukti foto terlebih dahulu.');
      return;
    }
    _message('Laporan siap dikirim. Foto baru diproses saat backend tersedia.');
  }
}

class _ParkingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = const Color(0xFF9D918A);
    canvas.drawRect(Offset.zero & size, paint);
    paint.color = const Color(0xFFD9D0C6);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * .08,
        size.height * .18,
        size.width * .48,
        size.height * .62,
      ),
      paint,
    );
    paint.color = const Color(0xFF776A64);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * .68,
        size.height * .16,
        size.width * .2,
        size.height * .64,
      ),
      paint,
    );
    paint.color = const Color(0xFF4A403C);
    canvas.drawOval(
      Rect.fromLTWH(
        size.width * .39,
        size.height * .35,
        size.width * .22,
        size.height * .38,
      ),
      paint,
    );
    paint.color = const Color(0xFF282322);
    canvas.drawCircle(
      Offset(size.width * .46, size.height * .7),
      size.height * .07,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * .56, size.height * .7),
      size.height * .07,
      paint,
    );
    paint.color = const Color(0xFFB7192B);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * .47,
        size.height * .38,
        size.width * .08,
        size.height * .2,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
