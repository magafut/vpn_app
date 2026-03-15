import 'package:flutter/material.dart';

import '../providers/vpn_provider.dart';
import '../theme/app_theme.dart';

/// Чип, показывающий текущий статус VPN-соединения.
///
/// Цвет и точка-индикатор анимированно меняются при изменении [state].
class StatusChip extends StatelessWidget {
  final VpnConnectionState state;
  final String statusText;

  const StatusChip({
    super.key,
    required this.state,
    required this.statusText,
  });

  Color _color() {
    switch (state) {
      case VpnConnectionState.connected:    return AppTheme.statusConnected;
      case VpnConnectionState.connecting:   return AppTheme.statusConnecting;
      case VpnConnectionState.disconnected: return AppTheme.statusDisconnected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Светящаяся точка
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.7),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 350),
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            child: Text(statusText),
          ),
        ],
      ),
    );
  }
}
