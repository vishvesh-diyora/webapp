import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

String _escapeHtml(String input) {
  return input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
}

String _printHtml({required String dataUrl, required String caption}) {
  final safeCaption = _escapeHtml(caption);
  return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Print QR code</title>
  <style>
    @page { margin: 16mm; }
    html, body {
      margin: 0;
      padding: 0;
      background: #fff;
      color: #111;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
    }
    main {
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      padding: 24px;
      box-sizing: border-box;
      text-align: center;
    }
    img {
      width: 280px;
      height: 280px;
      image-rendering: pixelated;
    }
    p {
      max-width: 420px;
      margin: 18px 0 0;
      word-break: break-word;
      font-size: 16px;
      line-height: 1.4;
    }
    button {
      margin-top: 24px;
      padding: 12px 22px;
      border: 0;
      border-radius: 10px;
      background: #111;
      color: #fff;
      font-size: 16px;
    }
    @media print {
      button { display: none; }
    }
  </style>
</head>
<body>
  <main>
    <img src="$dataUrl" alt="QR code" />
    <p>$safeCaption</p>
    <button type="button" onclick="window.print()">Print</button>
  </main>
  <script>
    function startPrint() {
      window.focus();
      window.print();
    }
    window.addEventListener('load', function () {
      setTimeout(startPrint, 250);
    });
  </script>
</body>
</html>
''';
}

void _writePrintDocument(web.Window target, String html) {
  target.document.open();
  target.document.write(html.toJS);
  target.document.close();
}

void _printWithIframe(String html) {
  final iframe = web.HTMLIFrameElement()
    ..style.position = 'fixed'
    ..style.right = '0'
    ..style.bottom = '0'
    ..style.width = '0'
    ..style.height = '0'
    ..style.border = '0';
  web.document.body?.append(iframe);
  final frameWindow = iframe.contentWindow;
  if (frameWindow == null) {
    iframe.remove();
    throw StateError('Could not open a print frame.');
  }
  _writePrintDocument(frameWindow, html);
  iframe.addEventListener(
    'load',
    ((web.Event _) {
      frameWindow.focus();
      frameWindow.print();
      Future<void>.delayed(const Duration(minutes: 2), () {
        iframe.remove();
      });
    }).toJS,
  );
  // about:blank writes may already be loaded; print shortly after write.
  // iOS Safari often ignores window.print inside a hidden frame, so the page
  // itself also shows a Print button.
  Future<void>.delayed(const Duration(milliseconds: 300), () {
    frameWindow.focus();
    frameWindow.print();
  });
}

/// Opens a print-ready page with the QR image.
///
/// Flutter web canvas printing is unreliable, so this prints a real HTML image.
/// Works in desktop browsers and in Android / iOS mobile browsers.
Future<void> printExportAdminQrCode({
  required Uint8List pngBytes,
  required String caption,
}) async {
  final dataUrl = 'data:image/png;base64,${base64Encode(pngBytes)}';
  final html = _printHtml(dataUrl: dataUrl, caption: caption);

  final opened = web.window.open('about:blank', '_blank');
  if (opened != null) {
    _writePrintDocument(opened, html);
    opened.focus();
    return;
  }

  _printWithIframe(html);
}
