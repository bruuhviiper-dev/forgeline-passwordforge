import 'package:flutter/foundation.dart';
import '../models/password_job.dart';
import '../database/db_helper.dart';

class JobProvider extends ChangeNotifier {
  List<PasswordJob> _jobs = [];
  List<PasswordJob> get jobs => _jobs;

  Future<void> init() async {
    await _load();
  }

  Future<void> _load() async {
    final db = await DbHelper.db;
    final rows = await db.query('jobs', orderBy: 'created_at DESC');
    _jobs = rows.map(PasswordJob.fromMap).toList();
    notifyListeners();
  }

  Future<void> addJob(PasswordJob job) async {
    final db = await DbHelper.db;
    await db.insert('jobs', job.toMap());
    _jobs.insert(0, job);
    notifyListeners();
  }

  Future<void> deleteJob(String id) async {
    final db = await DbHelper.db;
    await db.delete('jobs', where: 'id = ?', whereArgs: [id]);
    _jobs.removeWhere((j) => j.id == id);
    notifyListeners();
  }
}
