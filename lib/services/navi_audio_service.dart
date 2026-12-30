import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

typedef _GetProcessHeapNative = IntPtr Function();
typedef _GetProcessHeapDart = int Function();

typedef _HeapAllocNative = Pointer<Uint16> Function(
  IntPtr hHeap,
  Uint32 dwFlags,
  IntPtr dwBytes,
);
typedef _HeapAllocDart = Pointer<Uint16> Function(
  int hHeap,
  int dwFlags,
  int dwBytes,
);

typedef _HeapFreeNative = Int32 Function(
  IntPtr hHeap,
  Uint32 dwFlags,
  Pointer<Uint16> lpMem,
);
typedef _HeapFreeDart = int Function(
  int hHeap,
  int dwFlags,
  Pointer<Uint16> lpMem,
);

typedef _MciSendStringWNative = Int32 Function(
  Pointer<Uint16> lpszCommand,
  Pointer<Uint16> lpszReturnString,
  Uint32 cchReturn,
  IntPtr hwndCallback,
);
typedef _MciSendStringWDart = int Function(
  Pointer<Uint16> lpszCommand,
  Pointer<Uint16> lpszReturnString,
  int cchReturn,
  int hwndCallback,
);

/// Zero-dependency Windows native audio player (winmm.dll MCI) for NAVI intro.
class NaviAudioService {
  NaviAudioService._();

  static const _alias = 'navi_present_day';
  static bool _playedOnce = false;
  static Timer? _stopTimer;
  static Timer? _fadeTimer;

  static DynamicLibrary? _kernel32;
  static DynamicLibrary? _winmm;
  static _GetProcessHeapDart? _getProcessHeap;
  static _HeapAllocDart? _heapAlloc;
  static _HeapFreeDart? _heapFree;
  static _MciSendStringWDart? _mciSendStringW;

  static bool _ensureBound() {
    if (!Platform.isWindows) return false;
    if (_mciSendStringW != null) return true;
    try {
      _kernel32 = DynamicLibrary.open('kernel32.dll');
      _winmm = DynamicLibrary.open('winmm.dll');
      _getProcessHeap = _kernel32!
          .lookupFunction<_GetProcessHeapNative, _GetProcessHeapDart>(
            'GetProcessHeap',
          );
      _heapAlloc = _kernel32!
          .lookupFunction<_HeapAllocNative, _HeapAllocDart>('HeapAlloc');
      _heapFree = _kernel32!
          .lookupFunction<_HeapFreeNative, _HeapFreeDart>('HeapFree');
      _mciSendStringW = _winmm!
          .lookupFunction<_MciSendStringWNative, _MciSendStringWDart>(
            'mciSendStringW',
          );
      return true;
    } catch (e) {
      debugPrint('NaviAudioService bind error: $e');
      return false;
    }
  }

  static int _mci(String command) {
    if (!_ensureBound()) return -1;
    final heap = _getProcessHeap!();
    final units = command.codeUnits;
    final byteLen = (units.length + 1) * 2;
    final ptr = _heapAlloc!(heap, 0x08, byteLen); // HEAP_ZERO_MEMORY
    if (ptr.address == 0) return -1;
    try {
      for (int i = 0; i < units.length; i++) {
        ptr[i] = units[i];
      }
      ptr[units.length] = 0;
      return _mciSendStringW!(ptr, nullptr, 0, 0);
    } finally {
      _heapFree!(heap, 0, ptr);
    }
  }

  static Future<String?> _resolveAudioPath() async {
    // 1. Check bundled release asset path directly on disk
    final exeDir = p.dirname(Platform.resolvedExecutable);
    final bundled = p.join(
      exeDir,
      'data',
      'flutter_assets',
      'assets',
      'present_day.mp3',
    );
    if (await File(bundled).exists()) {
      return bundled;
    }

    // 2. Fallback: extract asset from rootBundle to temp
    try {
      final data = await rootBundle.load('assets/present_day.mp3');
      final tmpFile = File(p.join(Directory.systemTemp.path, 'navi_present_day.mp3'));
      await tmpFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
      return tmpFile.path;
    } catch (e) {
      debugPrint('NaviAudioService asset load error: $e');
      return null;
    }
  }

  /// Play the "Present Day, Present Time" intro sound.
  /// If [onlyOnce] is true, only plays on first entry into HomeScreen.
  static Future<void> playIntro({bool onlyOnce = true}) async {
    if (!Platform.isWindows) return;
    if (onlyOnce && _playedOnce) return;
    _playedOnce = true;

    final filePath = await _resolveAudioPath();
    if (filePath == null) return;

    _stopTimer?.cancel();
    _fadeTimer?.cancel();
    _mci('close $_alias');
    final openRes = _mci('open "$filePath" type mpegvideo alias $_alias');
    if (openRes == 0) {
      // Full volume start, synced with Copland OS 8.8s boot choreography.
      // Smoothly fades out from 8.1s -> 8.8s right after "Hahahaha!" finishes.
      _mci('setaudio $_alias volume to 1000');
      _mci('play $_alias');
      _stopTimer = Timer(const Duration(milliseconds: 8100), _fadeOutAndStop);
    } else {
      debugPrint('NaviAudioService MCI open failed: $openRes');
    }
  }

  static void _fadeOutAndStop() {
    _fadeTimer?.cancel();
    int vol = 1000;
    _fadeTimer = Timer.periodic(const Duration(milliseconds: 70), (timer) {
      vol -= 100;
      if (vol <= 0) {
        timer.cancel();
        stop();
      } else {
        _mci('setaudio $_alias volume to $vol');
      }
    });
  }

  static void stop() {
    _stopTimer?.cancel();
    _stopTimer = null;
    _fadeTimer?.cancel();
    _fadeTimer = null;
    if (!Platform.isWindows) return;
    _mci('stop $_alias');
    _mci('close $_alias');
  }
}
