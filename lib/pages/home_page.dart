import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/log_belajar.dart';
import '../repositories/log_belajar_repository.dart';
import 'auth_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _repository = LogBelajarRepository();
  List<LogBelajar> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    try {
      final data = await _repository.fetchAll();
      if (!mounted) return;
      setState(() => _logs = data);
    } catch (e) {
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => const AuthPage()));
    } catch (e) {
      _showSnackBar('Gagal keluar dari akun: $e', isError: true);
    }
  }

  Future<void> _showLogFormDialog({LogBelajar? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _LogBelajarFormDialog(
        repository: _repository,
        existing: existing,
        onError: (msg) => _showSnackBar(msg, isError: true),
      ),
    );

    if (saved == true) {
      _showSnackBar(
        existing == null
            ? 'Catatan belajar berhasil ditambahkan.'
            : 'Catatan belajar berhasil diperbarui.',
      );
      await _loadLogs();
    }
  }

  Future<void> _confirmDelete(LogBelajar item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan Belajar'),
        content: Text(
          'Apakah Anda yakin ingin menghapus materi "${item.materi}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _repository.delete(item.id);
      if (!mounted) return;
      _showSnackBar('Catatan berhasil dihapus.');
      await _loadLogs();
    } catch (e) {
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final userEmail =
        Supabase.instance.client.auth.currentUser?.email ?? 'Pengguna';
    final totalMenit = _logs.fold<int>(
      0,
      (sum, item) => sum + item.durasiMenit,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'StudyLog SDG4 - 097',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: _loadLogs,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Keluar (Sign Out)',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadLogs,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Akun Aktif: $userEmail',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox(
                          label: 'Total Sesi Belajar',
                          value: '${_logs.length} Sesi',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatBox(
                          label: 'Total Durasi Literasi',
                          value: '$totalMenit Menit',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_logs.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.auto_stories_outlined,
                      size: 40,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada catatan log belajar.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tekan tombol + Tambah Log untuk mencatat aktivitas belajar Anda.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              ..._logs.map(
                (item) => Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: Text(
                      item.materi,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sumber: ${item.sumberBelajar}'),
                          const SizedBox(height: 2),
                          Text(
                            'Durasi: ${item.durasiMenit} menit  •  Tanggal: ${_formatDate(item.tanggal)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showLogFormDialog(existing: item),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Colors.red.shade700,
                          ),
                          onPressed: () => _confirmDelete(item),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showLogFormDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Log'),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _LogBelajarFormDialog extends StatefulWidget {
  final LogBelajarRepository repository;
  final LogBelajar? existing;
  final void Function(String message) onError;

  const _LogBelajarFormDialog({
    required this.repository,
    required this.onError,
    this.existing,
  });

  @override
  State<_LogBelajarFormDialog> createState() => _LogBelajarFormDialogState();
}

class _LogBelajarFormDialogState extends State<_LogBelajarFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _materiController;
  late final TextEditingController _sumberController;
  late final TextEditingController _durasiController;
  late DateTime _selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _materiController = TextEditingController(
      text: widget.existing?.materi ?? '',
    );
    _sumberController = TextEditingController(
      text: widget.existing?.sumberBelajar ?? '',
    );
    _durasiController = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.durasiMenit.toString()
          : '',
    );
    _selectedDate = widget.existing?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _materiController.dispose();
    _sumberController.dispose();
    _durasiController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final materi = _materiController.text.trim();
    final sumber = _sumberController.text.trim();
    final durasi = int.parse(_durasiController.text.trim());

    try {
      if (widget.existing == null) {
        await widget.repository.create(
          materi: materi,
          sumberBelajar: sumber,
          durasiMenit: durasi,
          tanggal: _selectedDate,
        );
      } else {
        final updated = LogBelajar(
          id: widget.existing!.id,
          userId: widget.existing!.userId,
          materi: materi,
          sumberBelajar: sumber,
          durasiMenit: durasi,
          tanggal: _selectedDate,
          createdAt: widget.existing!.createdAt,
        );
        await widget.repository.update(updated);
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      widget.onError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_selectedDate.year.toString().padLeft(4, '0')}-'
        '${_selectedDate.month.toString().padLeft(2, '0')}-'
        '${_selectedDate.day.toString().padLeft(2, '0')}';

    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Tambah Log Belajar' : 'Edit Log Belajar',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _materiController,
                decoration: const InputDecoration(
                  labelText: 'Materi Belajar',
                  hintText: 'Contoh: Weak Supervision & Snorkel',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Materi wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sumberController,
                decoration: const InputDecoration(
                  labelText: 'Sumber Belajar',
                  hintText: 'Contoh: Dokumentasi Resmi / Jurnal IEEE',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Sumber belajar wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _durasiController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Durasi (Menit)',
                  hintText: 'Contoh: 45',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = int.tryParse(v ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Masukkan angka durasi lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text('Tanggal: $dateText'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
