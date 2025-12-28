import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class ImageUploader extends StatefulWidget {
  final String folder; // 'category-icons' | 'service-icons'
  final String? initialUrl;
  final String? initialObjectPath; // if known, used to delete old object on replace
  final void Function(String publicUrl, String objectPath) onChanged;
  final String label;
  final ValueChanged<bool>? onUploading; // notify parent to disable Save
  final int? idHint; // include row id in object name when present

  const ImageUploader({
    super.key,
    required this.folder,
    required this.onChanged,
    this.initialUrl,
    this.initialObjectPath,
    this.label = 'Icon',
    this.onUploading,
    this.idHint,
  });

  @override
  State<ImageUploader> createState() => _ImageUploaderState();
}

class _ImageUploaderState extends State<ImageUploader> {
  Uint8List? _bytes;
  String? _localName;
  String? _previewUrl; // after upload
  String? _objectPath; // after upload
  bool _uploading = false;

  static const _maxBytes = 1024 * 1024; // 1MB
  static const _allowedExt = ['png', 'jpg', 'jpeg', 'svg'];

  @override
  void initState() {
    super.initState();
    _previewUrl = widget.initialUrl;
    _objectPath = widget.initialObjectPath ?? _inferObjectPathFromPublicUrl(widget.initialUrl);
  }

  Future<void> _pick() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: false,
        withData: true,
        allowedExtensions: _allowedExt,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      if (file.bytes == null) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Failed to read file bytes')),
        );
        return;
      }
      if ((file.size) > _maxBytes) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Image too large. Max 1 MB')),
        );
        return;
      }
      final ext = (file.extension ?? '').toLowerCase();
      if (!_allowedExt.contains(ext)) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text('Unsupported type .$ext')),
        );
        return;
      }
      setState(() {
        _bytes = file.bytes;
        _localName = file.name;
      });
    } catch (e) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('Pick failed: $e')),
      );
    }
  }

  Future<void> _upload() async {
    if (_bytes == null || _localName == null) return;
    setState(() => _uploading = true);
    widget.onUploading?.call(true);
    final sb = Supabase.instance.client;
    final now = DateTime.now().millisecondsSinceEpoch;
    final ext = _localName!.split('.').last.toLowerCase();
    final key = const Uuid().v4();
    final idPart = (widget.idHint != null && widget.idHint! > 0) ? '${widget.idHint}-' : '';
    final path = '${widget.folder}/$idPart$key-$now.$ext';
    try {
      // Upload to public bucket 'images'
      await sb.storage.from('images').uploadBinary(path, _bytes!,
          fileOptions: FileOptions(contentType: _contentTypeForExt(ext)));
      final publicUrl = sb.storage.from('images').getPublicUrl(path);

      // Best-effort delete old
      final old = _objectPath ?? widget.initialObjectPath;
      if (old != null && old.isNotEmpty && old != path) {
        try { await sb.storage.from('images').remove([old]); } catch (_) {}
      }

      setState(() {
        _previewUrl = publicUrl;
        _objectPath = path;
        _bytes = null;
        _localName = null;
      });
      widget.onChanged(publicUrl, path);
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Upload complete')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
      widget.onUploading?.call(false);
    }
  }

  String? _inferObjectPathFromPublicUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    // Typical public URL contains '/object/public/images/<path>'
    final marker = '/object/public/';
    final idx = url.indexOf(marker);
    if (idx == -1) return null;
    final rest = url.substring(idx + marker.length); // images/<path>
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
            if (_localName != null) Expanded(child: Text(_localName!, overflow: TextOverflow.ellipsis)),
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
