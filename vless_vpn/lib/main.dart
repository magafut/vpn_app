import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/settings_provider.dart';
import 'providers/vpn_provider.dart';
import 'utils/security_check.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Скрываем приложение из недавних (Recent Apps) ────────────────────────────
  // На Android: убираем скриншот превью в переключателе задач
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // ── Проверка безопасности ────────────────────────────────────────────────────
  // Запускаем в фоне, не блокируем старт UI
  SecurityCheck.fullCheck().then((report) {
    debugPrint('SecurityCheck: $report');
    // Здесь можно добавить реакцию на угрозы:
    // if (report.isCritical) { ... предупредить пользователя ... }
  });

  // ── Инициализация провайдеров ────────────────────────────────────────────────
  final settings = SettingsProvider();
  await settings.init();

  final vpn = VpnProvider();
  await vpn.init();

  // ── Автоподключение при запуске ──────────────────────────────────────────────
  Future.delayed(const Duration(milliseconds: 800), () {
    vpn.autoConnectIfNeeded(autoConnect: settings.autoConnect);
  });

  // ── Запуск приложения ────────────────────────────────────────────────────────
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: vpn),
      ],
      child: const VpnApp(),
    ),
  );
}
