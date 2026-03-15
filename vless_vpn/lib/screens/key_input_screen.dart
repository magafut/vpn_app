import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/vpn_provider.dart';
import '../theme/app_theme.dart';

/// Экран ввода и сохранения App Token.
class KeyInputScreen extends StatefulWidget {
  const KeyInputScreen({super.key});

  @override
  State<KeyInputScreen> createState() => _KeyInputScreenState();
}

class _KeyInputScreenState extends State<KeyInputScreen> {
  final _ctrl   = TextEditingController();
  String? _error;
  bool    _saving = false;

  @override
  void initState() {
    super.initState();
    // Предзаполняем, если токен уже сохранён
    final existing = context.read<VpnProvider>().token;
    if (existing.isNotEmpty) {
      _ctrl.text = existing;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // ── Логика ────────────────────────────────────────────────────────────────────

  void _validate(String value) {
    setState(() => _error = null);
  }

  Future<void> _pasteClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _ctrl.text = data!.text!.trim();
      _validate(_ctrl.text);
    }
  }

  Future<void> _save() async {
    final token = _ctrl.text.trim();
    if (token.isEmpty) {
      setState(() => _error = 'Введите токен');
      return;
    }

    setState(() { _saving = true; _error = null; });

    final saveErr = await context.read<VpnProvider>().saveToken(token);

    if (!mounted) return;
    setState(() => _saving = false);

    if (saveErr != null) {
      setState(() => _error = saveErr);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓  Токен сохранён'),
          backgroundColor: AppTheme.statusConnected,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _openCabinet() async {
    final uri = Uri.parse('https://yuldar.online:8443');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Не удалось открыть браузер'),
            backgroundColor: AppTheme.statusDisconnected,
          ),
        );
      }
    }
  }

  // ── UI ────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final hasText = _ctrl.text.trim().isNotEmpty;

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
          'App Token',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Подсказка ─────────────────────────────────────────────────
              _InfoBox(
                text: 'Введите токен из личного кабинета yuldar.online.\n'
                      'Токен привязан к вашей подписке и устройству.',
              ),

              const SizedBox(height: 22),

              // ── Метка ─────────────────────────────────────────────────────
              const Text(
                'App Token',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),

              // ── Поле ввода ────────────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _error != null
                        ? AppTheme.statusDisconnected.withOpacity(0.5)
                        : hasText
                            ? AppTheme.statusConnected.withOpacity(0.4)
                            : Colors.white10,
                    width: 1.2,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    TextField(
                      controller: _ctrl,
                      onChanged: _validate,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'monospace',
                        letterSpacing: 0.5,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'eyJhbGciOiJIUzI1NiIsInR5c...',
                        hintStyle: TextStyle(color: Colors.white24, fontSize: 13),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.fromLTRB(16, 16, 44, 16),
                      ),
                    ),
                    if (hasText)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () { _ctrl.clear(); _validate(''); },
                          child: const Icon(Icons.clear, color: Colors.white24, size: 18),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // ── Ошибка ────────────────────────────────────────────────────
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _error != null
                    ? _ValidationRow(
                        icon:  Icons.error_outline,
                        color: AppTheme.statusDisconnected,
                        text:  _error!,
                      )
                    : const SizedBox.shrink(),
              ),

              const SizedBox(height: 18),

              // ── Кнопки ────────────────────────────────────────────────────
              _OutlinedBtn(
                icon:      Icons.content_paste_rounded,
                label:     'Вставить из буфера обмена',
                onPressed: _pasteClipboard,
              ),

              const SizedBox(height: 10),

              _OutlinedBtn(
                icon:      Icons.open_in_browser_rounded,
                label:     'Открыть личный кабинет',
                onPressed: _openCabinet,
              ),

              const SizedBox(height: 10),

              _GradientBtn(
                label:     _saving ? 'Сохранение...' : 'Сохранить токен',
                loading:   _saving,
                onPressed: _save,
              ),

              const Spacer(),

              // ── Подсказка внизу ───────────────────────────────────────────
              _HintBox(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Вспомогательные виджеты ───────────────────────────────────────────────────

class _InfoBox extends StatelessWidget {
  final String text;
  const _InfoBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color:        AppTheme.primaryBlue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppTheme.primaryBlue.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppTheme.primaryBlue, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidationRow extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   text;

  const _ValidationRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 5),
        Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 12))),
      ],
    );
  }
}

class _OutlinedBtn extends StatelessWidget {
  final IconData     icon;
  final String       label;
  final VoidCallback onPressed;

  const _OutlinedBtn({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon:      Icon(icon, size: 18),
        label:     Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white70,
          side:    const BorderSide(color: Colors.white24),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:   RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class _GradientBtn extends StatelessWidget {
  final String       label;
  final bool         loading;
  final VoidCallback onPressed;

  const _GradientBtn({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient:     loading ? null : AppTheme.buttonGradient,
          color:        loading ? Colors.white12 : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor:     Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: loading
              ? const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize:   15,
                  ),
                ),
        ),
      ),
    );
  }
}

class _HintBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:        Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Где получить токен:',
            style: TextStyle(color: Colors.white30, fontSize: 10.5),
          ),
          SizedBox(height: 4),
          Text(
            '1. Откройте yuldar.online:8443\n'
            '2. Войдите в личный кабинет\n'
            '3. Скопируйте App Token из раздела "Устройства"',
            style: TextStyle(color: Colors.white24, fontSize: 10.5, height: 1.6),
          ),
        ],
      ),
    );
  }
}
