import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:webapp/features/export_admin/export_admin_qr_print.dart';
import 'package:webapp/features/export_admin/export_admin_ui.dart';

const String kExportAdminQrTextKey = 'adminQrText';

/// Renders a printable PNG of [data] with a white quiet zone.
Future<Uint8List?> renderExportAdminQrPng(String data) async {
  final payload = data.trim();
  if (payload.isEmpty) return null;
  final validation = QrValidator.validate(
    data: payload,
    errorCorrectionLevel: QrErrorCorrectLevel.M,
  );
  if (!validation.isValid || validation.qrCode == null) return null;

  final painter = QrPainter.withQr(
    qr: validation.qrCode!,
    gapless: true,
    eyeStyle: const QrEyeStyle(
      eyeShape: QrEyeShape.square,
      color: Color(0xFF000000),
    ),
    dataModuleStyle: const QrDataModuleStyle(
      dataModuleShape: QrDataModuleShape.square,
      color: Color(0xFF000000),
    ),
  );

  const size = 720.0;
  const pad = 56.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, size, size),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  canvas.save();
  canvas.translate(pad, pad);
  painter.paint(canvas, const Size(size - pad * 2, size - pad * 2));
  canvas.restore();
  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (bytes == null) return null;
  return bytes.buffer.asUint8List();
}

bool exportAdminQrPayloadIsValid(String data) {
  final payload = data.trim();
  if (payload.isEmpty) return false;
  return QrValidator.validate(
    data: payload,
    errorCorrectionLevel: QrErrorCorrectLevel.M,
  ).isValid;
}

class ExportAdminQrForm extends StatefulWidget {
  const ExportAdminQrForm({
    super.key,
    required this.initialText,
    required this.onChanged,
  });

  final String initialText;
  final ValueChanged<String> onChanged;

  @override
  State<ExportAdminQrForm> createState() => _ExportAdminQrFormState();
}

class _ExportAdminQrFormState extends State<ExportAdminQrForm> {
  late final TextEditingController _controller;
  Uint8List? _png;
  String _pngFor = '';
  int _renderToken = 0;
  bool _printing = false;

  String get _payload => _controller.text.trim();

  bool get _hasQr => _payload.isNotEmpty && exportAdminQrPayloadIsValid(_payload);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
    _preparePng();
  }

  @override
  void didUpdateWidget(covariant ExportAdminQrForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialText != widget.initialText &&
        _controller.text != widget.initialText) {
      _controller.text = widget.initialText;
      _preparePng();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _preparePng() async {
    final payload = _payload;
    if (!_hasQr) {
      if (_png != null || _pngFor.isNotEmpty) {
        setState(() {
          _png = null;
          _pngFor = '';
        });
      }
      return;
    }
    if (_png != null && _pngFor == payload) return;
    final token = ++_renderToken;
    final bytes = await renderExportAdminQrPng(payload);
    if (!mounted || token != _renderToken) return;
    setState(() {
      _png = bytes;
      _pngFor = payload;
    });
  }

  void _onTextChanged(String value) {
    widget.onChanged(value);
    setState(() {});
    _preparePng();
  }

  Future<void> _print() async {
    if (!_hasQr || _printing) return;
    final ready = (_png != null && _pngFor == _payload) ? _png : null;
    if (ready != null) {
      // Open print from the tap itself so mobile browsers do not block it.
      final printFuture = printExportAdminQrCode(pngBytes: ready, caption: _payload);
      setState(() => _printing = true);
      try {
        await printFuture;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Print failed: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _printing = false);
      }
      return;
    }
    setState(() => _printing = true);
    try {
      final png = await renderExportAdminQrPng(_payload);
      if (png != null && mounted) {
        setState(() {
          _png = png;
          _pngFor = _payload;
        });
      }
      if (png == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not prepare the QR code for printing.')),
          );
        }
        return;
      }
      await printExportAdminQrCode(pngBytes: png, caption: _payload);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Print failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final payload = _payload;
    final tooLong = payload.isNotEmpty && !exportAdminQrPayloadIsValid(payload);

    return ExportAdminSectionCard(
      icon: Icons.qr_code_2_outlined,
      title: 'QR code',
      subtitle: 'Type any text or link. It becomes a QR code you can print.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            textDirection: TextDirection.ltr,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.done,
            decoration: exportAdminInputDecoration(context, 'QR text or link'),
            onChanged: _onTextChanged,
          ),
          if (tooLong) ...[
            const SizedBox(height: 12),
            Text(
              'This text is too long for a QR code. Shorten it and try again.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          if (_hasQr) ...[
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.center,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: QrImageView(
                    data: payload,
                    version: QrVersions.auto,
                    size: 220,
                    gapless: true,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _printing ? null : _print,
              icon: _printing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.print_outlined, size: 18),
              label: Text(_printing ? 'Preparing print…' : 'Print'),
            ),
          ],
        ],
      ),
    );
  }
}
