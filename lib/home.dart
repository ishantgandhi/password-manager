import 'package:flutter/material.dart';

import 'accounts.dart';
import 'profile-page.dart';
import 'main.dart';
import 'qrscanner-page.dart';
import 'store.dart';
import 'totp-page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  int _codesVersion = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const AccountsPage(),
          AuthenticatorPage(key: ValueKey(_codesVersion), active: _tab == 1),
          // Built only while selected, so the camera is off on other tabs.
          _tab == 2
              ? QRScannerPage(
                  onScanned: (entry) async {
                    await Store.put('codes', entry);
                    if (!context.mounted) return;
                    showMessage(context, 'Added ${entry['label']}');
                    setState(() {
                      _codesVersion++;
                      _tab = 1;
                    });
                  })
              : const SizedBox(),
          const UserProfilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() {
          if (i == 1) _codesVersion++; // entries may have changed
          _tab = i;
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.key), label: 'Passwords'),
          NavigationDestination(icon: Icon(Icons.shield), label: 'Codes'),
          NavigationDestination(icon: Icon(Icons.qr_code), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
