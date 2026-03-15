import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/vpn_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/connect_button.dart';
import '../widgets/speed_indicator.dart';
import '../widgets/status_chip.dart';
import 'key_input_screen.dart';
import 'settings_screen.dart';

/// Главный экран — управление подключением, статус, трафик.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<VpnProvider>();

    return Scaffold(
      body: Container(
        // Фоновый вертикальный градиент
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.darkBackground, Color(0xFF090918)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _TopBar(onAddKey: () => _push(context, const KeyInputScreen())),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // ── Информация о сервере ──────────────────────────────
                      _ServerInfo(vpn: vpn),

                      const SizedBox(height: 44),

                      // ── Кнопка подключения ────────────────────────────────
                      ConnectButton(
                        state: vpn.connectionState,
                        onTap: vpn.toggleConnection,
                      ),

                      const SizedBox(height: 28),

                      // ── Статус ────────────────────────────────────────────
                      StatusChip(
                        state: vpn.connectionState,
                        statusText: vpn.statusText,
                      ),

                      const SizedBox(height: 12),

                      // ── Таймер ────────────────────────────────────────────
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: vpn.isConnected
                            ? _ConnectionTimer(time: vpn.connectionTime)
                            : const SizedBox.shrink(),
                      ),

                      const SizedBox(height: 32),

                      // ── Скорости ──────────────────────────────────────────
                      SpeedIndicator(
                        uploadSpeed: vpn.uploadSpeed,
                        downloadSpeed: vpn.downloadSpeed,
                      ),

                      const SizedBox(height: 20),

                      // ── Сообщение об ошибке ───────────────────────────────
                      if (vpn.errorMessage != null)
                        _ErrorBanner(
                          message: vpn.errorMessage!,
                          onDismiss: vpn.clearError,
                        ),

                      // ── Подсказка «добавьте ключ» ─────────────────────────
                      if (!vpn.hasConfig)
                        _NoConfigHint(
                          onTap: () => _push(context, const KeyInputScreen()),
                        ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // ── Нижняя навигация ──────────────────────────────────────────
              _BottomNav(
                onKey:      () => _push(context, const KeyInputScreen()),
                onSettings: () => _push(context, const SettingsScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

// ── Верхняя панель ────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final VoidCallback onAddKey;
  const _TopBar({required this.onAddKey});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          // Логотип + название
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.buttonGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.vpn_lock_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          const Text(
            'Cloud Sync',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          // Кнопка добавления ключа
          IconButton(
            onPressed: onAddKey,
            icon: const Icon(Icons.add_circle_outline, color: Colors.white60),
            tooltip: 'Добавить ключ',
          ),
        ],
      ),
    );
  }
}

// ── Информация о сервере ──────────────────────────────────────────────────────

class _ServerInfo extends StatelessWidget {
  final VpnProvider vpn;
  const _ServerInfo({required this.vpn});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'СЕРВЕР',
          style: TextStyle(color: Colors.white30, fontSize: 11, letterSpacing: 1.5),
        ),
        const SizedBox(height: 5),
        Text(
          vpn.config?.displayName ?? (vpn.hasConfig ? 'yuldar.online' : 'Токен не добавлен'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (vpn.config != null) ...[
          const SizedBox(height: 2),
          Text(
            '${vpn.config!.address}:${vpn.config!.port}  •  ${vpn.config!.security.toUpperCase()}',
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ] else if (vpn.hasConfig) ...[
          const SizedBox(height: 2),
          const Text(
            'api.yuldar.online  •  VLESS + REALITY',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

// ── Таймер соединения ─────────────────────────────────────────────────────────

class _ConnectionTimer extends StatelessWidget {
  final String time;
  const _ConnectionTimer({required this.time});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Время соединения',
          style: TextStyle(color: Colors.white30, fontSize: 11),
        ),
        const SizedBox(height: 3),
        Text(
          time.isEmpty ? '00:00:00' : time,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 20,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ── Баннер ошибки ─────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;

  const _ErrorBanner({required this.message, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppTheme.statusDisconnected.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.statusDisconnected.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.statusDisconnected, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppTheme.statusDisconnected, fontSize: 13),
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: const Icon(Icons.close, color: Colors.white38, size: 16),
          ),
        ],
      ),
    );
  }
}

// ── Подсказка «добавьте ключ» ─────────────────────────────────────────────────

class _NoConfigHint extends StatelessWidget {
  final VoidCallback onTap;
  const _NoConfigHint({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.primaryPurple.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.vpn_key_rounded, color: AppTheme.primaryPurple, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Нажмите, чтобы добавить токен\nи начать работу',
                style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.4),
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 13),
          ],
        ),
      ),
    );
  }
}

// ── Нижняя навигация ──────────────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  final VoidCallback onKey;
  final VoidCallback onSettings;

  const _BottomNav({required this.onKey, required this.onSettings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.home_rounded,     label: 'Главная',  active: true,  onTap: () {}),
          _NavItem(icon: Icons.vpn_key_rounded,  label: 'Ключ',     active: false, onTap: onKey),
          _NavItem(icon: Icons.settings_rounded, label: 'Настройки',active: false, onTap: onSettings),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData     icon;
  final String       label;
  final bool         active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppTheme.primaryPurple : Colors.white38;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(color: color, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
