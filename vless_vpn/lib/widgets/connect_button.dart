import 'package:flutter/material.dart';

import '../providers/vpn_provider.dart';
import '../theme/app_theme.dart';

/// Большая анимированная круглая кнопка подключения/отключения.
///
/// - В состоянии [VpnConnectionState.connecting] пульсирует и вращает иконку.
/// - Цвет фона и свечения меняется в зависимости от [state].
class ConnectButton extends StatefulWidget {
  final VpnConnectionState state;
  final VoidCallback onTap;

  const ConnectButton({
    super.key,
    required this.state,
    required this.onTap,
  });

  @override
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton>
    with TickerProviderStateMixin {
  // Анимация масштаба (пульсация при подключении)
  late final AnimationController _pulseCtrl;
  late final Animation<double>   _pulseAnim;

  // Анимация вращения иконки при подключении
  late final AnimationController _spinCtrl;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _applyAnimations();
  }

  @override
  void didUpdateWidget(ConnectButton old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _applyAnimations();
  }

  void _applyAnimations() {
    if (widget.state == VpnConnectionState.connecting) {
      _pulseCtrl.repeat(reverse: true);
      _spinCtrl.repeat();
    } else {
      _pulseCtrl
        ..stop()
        ..reset();
      _spinCtrl
        ..stop()
        ..reset();
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  // ── Вспомогательные ──────────────────────────────────────────────────────────

  Color _stateColor() {
    switch (widget.state) {
      case VpnConnectionState.connected:    return AppTheme.statusConnected;
      case VpnConnectionState.connecting:   return AppTheme.statusConnecting;
      case VpnConnectionState.disconnected: return AppTheme.statusDisconnected;
    }
  }

  String _buttonLabel() {
    switch (widget.state) {
      case VpnConnectionState.connected:    return 'ОТКЛЮЧИТЬ';
      case VpnConnectionState.connecting:   return 'ОТМЕНА';
      case VpnConnectionState.disconnected: return 'ПОДКЛЮЧИТЬ';
    }
  }

  Widget _buttonIcon(Color color) {
    if (widget.state == VpnConnectionState.connecting) {
      return AnimatedBuilder(
        animation: _spinCtrl,
        builder: (_, child) => Transform.rotate(
          angle: _spinCtrl.value * 6.2832, // 2π
          child: child,
        ),
        child: Icon(Icons.sync_rounded, color: Colors.white, size: 32),
      );
    }
    return Icon(
      widget.state == VpnConnectionState.connected
          ? Icons.power_settings_new_rounded
          : Icons.power_settings_new_outlined,
      color: Colors.white,
      size: 32,
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final color = _stateColor();

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (_, child) => Transform.scale(
          scale: widget.state == VpnConnectionState.connecting
              ? _pulseAnim.value
              : 1.0,
          child: child,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Внешнее размытое свечение
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.07),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.25),
                    blurRadius: 35,
                    spreadRadius: 12,
                  ),
                ],
              ),
            ),

            // Средний полупрозрачный круг
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 155,
              height: 155,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.12),
              ),
            ),

            // Основная кнопка
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withOpacity(0.85), color],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.45),
                    blurRadius: 18,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buttonIcon(color),
                  const SizedBox(height: 5),
                  Text(
                    _buttonLabel(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
