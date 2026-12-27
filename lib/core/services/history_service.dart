import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../models/history_entry.dart';
import '../ads/ads_service.dart';
import 'storage_service.dart';

/// Locally persisted measurement history (GetStorage, JSON list).
class HistoryService extends GetxService {
  HistoryService(this._storage);

  final StorageService _storage;
  final entries = <HistoryEntry>[].obs;
  static const _maxEntries = 500;

  HistoryService init() {
    final raw = _storage.read<String>(StorageKeys.history);
    if (raw != null) {
      try {
        final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
        entries.assignAll(list.map(HistoryEntry.fromJson));
      } catch (_) {
        entries.clear();
      }
    }
    return this;
  }

  Future<void> _persist() => _storage.write(
    StorageKeys.history,
    jsonEncode(entries.map((e) => e.toJson()).toList()),
  );

  Future<void> add({
    required String toolId,
    required String toolName,
    required String value,
    String? details,
    bool showSnack = true,
  }) async {
    final entry = HistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      toolId: toolId,
      toolName: toolName,
      value: value,
      details: details,
      createdAt: DateTime.now(),
    );
    entries.insert(0, entry);
    if (entries.length > _maxEntries) {
      entries.removeRange(_maxEntries, entries.length);
    }
    await _persist();
    AdsService.maybe?.showInterstitial(AdsService.placementSave);
    if (showSnack) {
      Get.closeCurrentSnackbar();
      Get.snackbar(
        'Saved to history',
        '$toolName · $value',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.bookmark_added_rounded),
      );
    }
  }

  Future<void> remove(String id) async {
    entries.removeWhere((e) => e.id == id);
    await _persist();
  }

  Future<void> clear() async {
    entries.clear();
    await _persist();
  }

  Future<void> copy(HistoryEntry e) async {
    await Clipboard.setData(ClipboardData(text: e.toShareText()));
    Get.closeCurrentSnackbar();
    Get.snackbar(
      'Copied',
      e.value,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 1),
    );
  }

  Future<void> share(HistoryEntry e) =>
      SharePlus.instance.share(ShareParams(text: e.toShareText()));

  Future<void> shareAll() {
    final text = entries.map((e) => e.toShareText()).join('\n\n');
    return SharePlus.instance.share(
      ShareParams(text: text, subject: 'MeasureKit history'),
    );
  }
}
