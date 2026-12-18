import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/log_belajar.dart';

class LogBelajarRepository {
  final SupabaseClient _client;

  LogBelajarRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  static const String _tableName = 'log_belajar';
  static const String _selectColumns =
      'id, user_id, materi, sumber_belajar, durasi_menit, tanggal, created_at';

  Future<List<LogBelajar>> fetchAll() async {
    try {
      final response = await _client
          .from(_tableName)
          .select(_selectColumns)
          .order('tanggal', ascending: false)
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) => LogBelajar.fromMap(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Gagal memuat data (${e.code}): ${e.message}');
    } catch (e) {
      throw Exception('Terjadi kesalahan jaringan saat memuat data: $e');
    }
  }

  Future<void> create({
    required String materi,
    required String sumberBelajar,
    required int durasiMenit,
    required DateTime tanggal,
  }) async {
    try {
      final formattedDate =
          '${tanggal.year.toString().padLeft(4, '0')}-'
          '${tanggal.month.toString().padLeft(2, '0')}-'
          '${tanggal.day.toString().padLeft(2, '0')}';

      await _client.from(_tableName).insert({
        'materi': materi,
        'sumber_belajar': sumberBelajar,
        'durasi_menit': durasiMenit,
        'tanggal': formattedDate,
      });
    } on PostgrestException catch (e) {
      throw Exception('Gagal menambah catatan (${e.code}): ${e.message}');
    } catch (e) {
      throw Exception('Kesalahan jaringan saat menyimpan data: $e');
    }
  }

  Future<void> update(LogBelajar log) async {
    try {
      await _client
          .from(_tableName)
          .update(log.toPayloadMap())
          .eq('id', log.id);
    } on PostgrestException catch (e) {
      throw Exception('Gagal memperbarui catatan (${e.code}): ${e.message}');
    } catch (e) {
      throw Exception('Kesalahan jaringan saat memperbarui data: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from(_tableName).delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception('Gagal menghapus catatan (${e.code}): ${e.message}');
    } catch (e) {
      throw Exception('Kesalahan jaringan saat menghapus data: $e');
    }
  }
}
