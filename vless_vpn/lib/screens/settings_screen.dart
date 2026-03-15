import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/settings_provider.dart';
import '../providers/vpn_provider.dart';
import '../theme/app_theme.dart';

/// Экран настроек приложения.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final vpn      = context.watch<VpnProvider>();

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.darkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Настройки',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [

            // ─── Раздел: Соединение ──────────────────────────────────────────
            _SectionTitle('Соединение'),
            _Card(children: [
              _SwitchTile(
                icon: Icons.power_settings_new_rounded,
                iconColor: AppTheme.statusConnected,
                title: 'Автоподключение',
                subtitle: 'Подключаться при запуске приложения',
                value: settings.autoConnect,
                onChanged: (_) => settings.toggleAutoConnect(),
              ),
            ]),

            const SizedBox(height: 22),

            // ─── Раздел: Интерфейс ───────────────────────────────────────────
            _SectionTitle('Интерфейс'),
            _Card(children: [
              _SwitchTile(
                icon: Icons.dark_mode_rounded,
                iconColor: AppTheme.primaryPurple,
                title: 'Тёмная тема',
                subtitle: 'Переключить тему оформления',
                value: settings.isDarkTheme,
                onChanged: (_) => settings.toggleTheme(),
              ),
            ]),

            const SizedBox(height: 22),

            // ─── Раздел: О приложении ─────────────────────────────────────────
            _SectionTitle('О приложении'),
            _Card(children: [
              _InfoTile(
                icon: Icons.info_outline_rounded,
                iconColor: AppTheme.primaryBlue,
                title: 'Версия',
                value: settings.appVersion,
              ),
              const _Divider(),
              _InfoTile(
                icon: Icons.shield_outlined,
                iconColor: AppTheme.primaryPurple,
                title: 'Протокол',
                value: 'VLESS + XTLS-Reality',
              ),
              const _Divider(),
              _InfoTile(
                icon: Icons.memory_rounded,
                iconColor: Colors.white38,
                title: 'Движок',
                value: 'Xray-core',
              ),
            ]),

            const SizedBox(height: 22),

            // ─── Раздел: Поддержка ────────────────────────────────────────────
            _SectionTitle('Поддержка'),
            _Card(children: [
              _ActionTile(
                icon: Icons.send_rounded, // Telegram-style иконка
                iconColor: const Color(0xFF2AABEE),
                title: 'Telegram поддержка',
                subtitle: 'Написать в чат поддержки',
                onTap: () => _openUrl(context, SettingsProvider.telegramSupportUrl),
              ),
            ]),

            // ─── Раздел: Данные (показывается только если есть ключ) ──────────
            if (vpn.hasConfig) ...[
              const SizedBox(height: 22),
              _SectionTitle('Данные'),
              _Card(children: [
                _ActionTile(
                  icon: Icons.delete_outline_rounded,
                  iconColor: AppTheme.statusDisconnected,
                  title: 'Удалить токен',
                  subtitle: 'Сбросить сохранённую конфигурацию',
                  onTap: () => _confirmDelete(context, vpn),
                ),
              ]),
            ],
          ],
        ),
      ),
    );
  }

  // ── Утилиты ──────────────────────────────────────────────────────────────────

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Не удалось открыть ссылку'),
            backgroundColor: AppTheme.statusDisconnected,
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, VpnProvider vpn) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        title: const Text('Удалить токен?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Сохранённый токен будет удалён. '
          'Для подключения потребуется добавить новый токен.',
          style: TextStyle(color: Colors.white60),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Удалить',
              style: TextStyle(color: AppTheme.statusDisconnected),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await vpn.deleteConfig();
    }
  }
}

// ── Компоненты UI ─────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: Colors.white30,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.8,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(indent: 56, endIndent: 0, height: 1, color: Colors.white10);
  }
}

/// Тайл с иконкой и Switch.
class _SwitchTile extends StatelessWidget {
  final IconData         icon;
  final Color            iconColor;
  final String           title;
  final String           subtitle;
  final bool             value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(14, 4, 10, 4),
      leading: _IconBox(icon: icon, color: iconColor),
      title: Text(title,    style: const TextStyle(color: Colors.white,   fontSize: 14.5)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
      trailing: Switch(value: value, onChanged: onChanged, activeColor: AppTheme.primaryPurple),
    );
  }
}

/// Тайл только с текстовой информацией.
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color    iconColor;
  final String   title;
  final String   value;

  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      leading: _IconBox(icon: icon, color: iconColor),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14.5)),
      trailing: Text(value, style: const TextStyle(color: Colors.white38, fontSize: 13)),
    );
  }
}

/// Тайл с действием (стрелка вправо).
class _ActionTile extends StatelessWidget {
  final IconData     icon;
  final Color        iconColor;
  final String       title;
  final String       subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      leading: _IconBox(icon: icon, color: iconColor),
      title: Text(title,    style: const TextStyle(color: Colors.white,   fontSize: 14.5)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
    );
  }
}

/// Иконка в закруглённом квадрате.
class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color    color;
  const _IconBox({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}
