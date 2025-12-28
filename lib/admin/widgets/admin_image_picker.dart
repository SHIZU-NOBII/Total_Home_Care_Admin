import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class AdminImagePicker extends StatefulWidget {
  final String? initialUrl;
  final String folder; // 'category-icons' | 'service-icons'
  final int? rowId; // when present, prefix into filename
  final void Function(String publicUrl, String objectPath) onUploaded;
  final ValueChanged<bool>? onUploading;

  const AdminImagePicker({
    super.key,
    required this.folder,
    required this.onUploaded,
    this.initialUrl,
    this.rowId,
    this.onUploading,
  });

  @override
  State<AdminImagePicker> createState() => _AdminImagePickerState();
}

class _AdminImagePickerState extends State<AdminImagePicker> {
  Uint8List? _bytes;
  String? _localName;
  String? _previewUrl; // current remote URL
  String? _objectPath; // current remote object path
  bool _uploading = false;

  static const _maxBytes = 1024 * 1024; // 1MB
  static const _allowedExt = ['png', 'jpg', 'jpeg', 'svg'];

  @override
  void initState() {
    super.initState();
    _previewUrl = widget.initialUrl;
    _objectPath = _inferObjectPathFromPublicUrl(widget.initialUrl);
  }

  @override
  void didUpdateWidget(covariant AdminImagePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialUrl != widget.initialUrl) {
      _previewUrl = widget.initialUrl;
      _objectPath = _inferObjectPathFromPublicUrl(widget.initialUrl);
    }
  }

  Future<void> _pick() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: false,
        withData: true,
        allowedExtensions: _allowedExt,
      );
      if (res == null || res.files.isEmpty) return;
      final f = res.files.first;
      if (f.bytes == null) {
        _snack('Failed to read file bytes');
        return;
      }
      if (f.size > _maxBytes) {
        _snack('Image too large. Max 1 MB');
        return;
      }
      final ext = (f.extension ?? '').toLowerCase();
      if (!_allowedExt.contains(ext)) {
        _snack('Unsupported type .$ext');
        return;
      }
      setState(() {
        _bytes = f.bytes;
        _localName = f.name;
      });
    } catch (e) {
      _snack('Pick failed: $e');
    }
  }

  Future<void> _upload() async {
    if (_bytes == null || _localName == null) return;
    setState(() => _uploading = true);
    widget.onUploading?.call(true);
    try {
      final sb = Supabase.instance.client;
      final now = DateTime.now().millisecondsSinceEpoch;
      final ext = _localName!.split('.').last.toLowerCase();
      final key = const Uuid().v4();
      final idPart = (widget.rowId != null && widget.rowId! > 0) ? '${widget.rowId}-' : '';
      final objectPath = '${widget.folder}/$idPart$key-$now.$ext';
      await sb.storage.from('images').uploadBinary(
            objectPath,
            _bytes!,
            fileOptions: FileOptions(contentType: _contentTypeForExt(ext)),
          );
      final publicUrl = sb.storage.from('images').getPublicUrl(objectPath);

      // Best-effort delete previous
      final old = _objectPath;
      if (old != null && old.isNotEmpty) {
        try { await sb.storage.from('images').remove([old]); } catch (_) {}
      }

      setState(() {
        _previewUrl = publicUrl;
        _objectPath = objectPath;
        _bytes = null;
        _localName = null;
      });
      widget.onUploaded(publicUrl, objectPath);
      _snack('Upload complete');
    } catch (e) {
      _snack('Upload failed: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
      widget.onUploading?.call(false);
    }
  }

  String? _inferObjectPathFromPublicUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    final marker = '/object/public/';
    final i = url.indexOf(marker);
    if (i == -1) return null;
    final rest = url.substring(i + marker.length); // images/<path>
    if (!rest.startsWith('images/')) return null;
    return rest.substring('images/'.length);
  }

  String _contentTypeForExt(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'svg':
        return 'image/svg+xml';
      default:
        return 'application/octet-stream';
    }
  }

  void _snack(String msg) {
    final sc = ScaffoldMessenger.maybeOf(context);
    if (sc != null) sc.showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final hasPicked = _bytes != null;
    final hasRemote = _previewUrl != null && _previewUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            FilledButton.tonal(
              onPressed: _uploading ? null : _pick,
              child: Text(hasPicked ? 'Choose another' : 'Choose icon'),
            ),
            const SizedBox(width: 8),
            if (hasPicked)
              FilledButton(
                onPressed: _uploading ? null : _upload,
                child: _uploading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Upload'),
              ),
            const SizedBox(width: 12),
            if (_localName != null)
              Expanded(
                child: Text(_localName!, overflow: TextOverflow.ellipsis),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: hasPicked
                      ? Image.memory(_bytes!, fit: BoxFit.cover)
                      : hasRemote
                          ? Image.network(_previewUrl!, fit: BoxFit.cover)
                          : const Center(child: Icon(Icons.image, color: Colors.grey)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            if (hasRemote)
              Expanded(
                child: Text(
                  _previewUrl!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
