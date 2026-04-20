import 'dart:io';
import 'package:flutter/services.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/domain/usecases/export_data.dart';
import 'package:gestcrm/domain/usecases/import_data.dart';
import 'package:gestcrm/presentation/providers/gestantes_provider.dart';
import 'package:gestcrm/presentation/providers/metrics_provider.dart';
import 'package:share_plus/share_plus.dart';

final exportDataProvider = Provider((ref) => ExportData(ref.watch(gestanteRepositoryProvider)));
final importDataProvider = Provider((ref) => ImportData(ref.watch(gestanteRepositoryProvider)));

class SettingsViewModel {
  final Ref _ref;

  SettingsViewModel(this._ref);

  Future<void> exportData() async {
    final exportData = _ref.read(exportDataProvider);
    final json = await exportData();
    await Share.share(json, subject: 'Backup GestCRM');
  }

  Future<void> importData() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();
      
      final importData = _ref.read(importDataProvider);
      await importData(jsonString);
      
      _ref.invalidate(gestantesNotifierProvider);
      _ref.invalidate(metricsProvider);
    }
  }

  Future<void> importFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data != null && data.text != null) {
      final importData = _ref.read(importDataProvider);
      await importData(data.text!);
      
      _ref.invalidate(gestantesNotifierProvider);
      _ref.invalidate(metricsProvider);
    } else {
      throw Exception("Área de transferência vazia");
    }
  }

  Future<void> clearAllData() async {
    final repository = _ref.read(gestanteRepositoryProvider);
    await repository.clearAll();
    
    // Invalida os providers para atualizar a UI
    _ref.invalidate(gestantesNotifierProvider);
    _ref.invalidate(metricsProvider);
  }
}

final settingsViewModelProvider = Provider((ref) => SettingsViewModel(ref));
