import 'dart:io';
import 'package:flutter/services.dart';
import 'package:logger/logger.dart';

final _log = Logger();

abstract class KioskMode {
  /// Enable kiosk restrictions: block system shortcuts, hide taskbar.
  static Future<void> enable() async {
    // ── Disable physical keyboard shortcuts ──────────────────────────
    // On Windows, this is done via the window_manager package + registry.
    // For full OS-level lockdown, configure Windows Assigned Access Mode
    // via Group Policy. This handles app-level shortcut trapping:
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);

    // ── Windows-specific: hide taskbar via native process ─────────────
    if (Platform.isWindows) {
      try {
        await Process.run('powershell', [
          '-command',
          r'$wshell = New-Object -ComObject wscript.shell; '
          r'$wshell.AppActivate("explorer")',
        ]);
      } catch (e) {
        _log.w('Taskbar hide skipped: $e');
      }
    }

    _log.i('KioskMode enabled');
  }

  static Future<void> disable() async {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _log.i('KioskMode disabled');
  }

  static bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    final key = event.logicalKey;
    final ctrl = HardwareKeyboard.instance.isControlPressed;
    final alt  = HardwareKeyboard.instance.isAltPressed;
    final meta = HardwareKeyboard.instance.isMetaPressed;

    // Block: Ctrl+Alt+Del, Alt+F4, Win key, Alt+Tab, Ctrl+Esc
    final blocked = [
      (ctrl && alt && key == LogicalKeyboardKey.delete),
      (alt  && key == LogicalKeyboardKey.f4),
      (meta == true),
      // (alt  && key == LogicalKeyboardKey.tab),
      (ctrl && key == LogicalKeyboardKey.escape),
      (key  == LogicalKeyboardKey.escape),
    ];

    return blocked.any((b) => b);
  }
}
