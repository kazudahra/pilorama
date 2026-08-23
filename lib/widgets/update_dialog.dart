import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';

import '../services/update_service.dart';
import '../theme/app_theme.dart';
import '../localization/app_text.dart';

/// Yangilanish mavjudligi haqidagi oynani ko'rsatadi.
/// "Bekor qilish" - oyna yopiladi, ilova odatdagidek davom etadi.
/// "Yangilash" - APK ilova ichida yuklab olinadi (tashqi brauzer
/// ochilmaydi) va yuklab bo'lgach avtomatik o'rnatish oynasi chiqadi.
Future<void> showUpdateDialog(BuildContext context, AppUpdateInfo info) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _UpdateDialogContent(info: info),
  );
}

class _UpdateDialogContent extends StatefulWidget {
  final AppUpdateInfo info;
  const _UpdateDialogContent({required this.info});

  @override
  State<_UpdateDialogContent> createState() => _UpdateDialogContentState();
}

class _UpdateDialogContentState extends State<_UpdateDialogContent> {
  bool _downloading = false;
  double? _progress;
  String? _error;

  Future<void> _startDownload() async {
    setState(() {
      _downloading = true;
      _error = null;
      _progress = null;
    });
    try {
      final path = await UpdateService.downloadApk(
        widget.info.url,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (!mounted) return;
      Navigator.pop(context);
      await OpenFilex.open(path);
    } catch (_) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = AppText.t(context, 'updateDownloadError');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.system_update_alt, color: AppColors.accent),
      title: Text(AppText.t(context, 'updateAvailableTitle')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${AppText.t(context, 'newVersionLabel')}: ${widget.info.version}'),
          if (widget.info.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(widget.info.notes, style: const TextStyle(fontSize: 13)),
          ],
          if (_downloading) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(value: _progress),
            const SizedBox(height: 8),
            Text(
              _progress != null
                  ? '${(_progress! * 100).toStringAsFixed(0)}%'
                  : AppText.t(context, 'downloadingLabel'),
              style: const TextStyle(fontSize: 12),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
          ],
        ],
      ),
      actions: _downloading
          ? []
          : [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppText.t(context, 'cancel')),
              ),
              FilledButton(
                onPressed: _startDownload,
                child: Text(AppText.t(context, 'updateButton')),
              ),
            ],
    );
  }
}
