import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

import 'main.dart';
import 'totp.dart';

class QRScannerPage extends StatefulWidget {
  final Future<void> Function(Map<String, dynamic>) onScanned;
  const QRScannerPage({super.key, required this.onScanned});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  final _key = GlobalKey(debugLabel: 'QR');
  bool _busy = false;

  void _onCreated(QRViewController controller) {
    controller.scannedDataStream.listen((scan) async {
      if (_busy || !mounted) return;
      _busy = true;
      final entry = parseOtpAuth(scan.code ?? '');
      if (entry == null) {
        showMessage(context, 'That is not an authenticator QR code');
        await Future.delayed(const Duration(seconds: 2));
        _busy = false;
        return;
      }
      await widget.onScanned(entry);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan')),
      body: Column(
        children: [
          Expanded(
            child: QRView(
              key: _key,
              onQRViewCreated: _onCreated,
              overlay: QrScannerOverlayShape(cutOutSize: 250),
              onPermissionSet: (_, allowed) {
                if (!allowed) {
                  showMessage(context, 'Allow camera access in Settings');
                }
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
                'Point the camera at an authenticator QR code.\nNo camera? Type the setup key instead.',
                textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
