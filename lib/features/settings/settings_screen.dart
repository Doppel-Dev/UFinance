import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/data/finance_provider.dart';
import '../../features/domain/entities.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showThemeSelector(BuildContext context, WidgetRef ref, AppThemeType current) {
    final colors = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tema y Apariencia', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Personaliza la paleta visual de UFinance:', style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 16),
              _buildThemeOption(
                ctx, ref,
                title: 'Modo Oscuro (Dark Royal)',
                subtitle: 'Estilo fintech azul noche profundo',
                icon: Icons.dark_mode,
                color: const Color(0xFF2563EB),
                type: AppThemeType.dark,
                current: current,
              ),
              const SizedBox(height: 8),
              _buildThemeOption(
                ctx, ref,
                title: 'Modo Claro (Light Minimal)',
                subtitle: 'Fondo blanco puro y alto contraste',
                icon: Icons.light_mode,
                color: const Color(0xFFF59E0B),
                type: AppThemeType.light,
                current: current,
              ),
              const SizedBox(height: 8),
              _buildThemeOption(
                ctx, ref,
                title: 'Esmeralda Neón (Emerald)',
                subtitle: 'Estilo verde inversión y crecimiento',
                icon: Icons.eco,
                color: const Color(0xFF10B981),
                type: AppThemeType.emerald,
                current: current,
              ),
              const SizedBox(height: 8),
              _buildThemeOption(
                ctx, ref,
                title: 'Púrpura Galáctico (Royal Purple)',
                subtitle: 'Gradiente morado profundo y moderno',
                icon: Icons.auto_awesome,
                color: const Color(0xFF8B5CF6),
                type: AppThemeType.purple,
                current: current,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeOption(
    BuildContext ctx,
    WidgetRef ref, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required AppThemeType type,
    required AppThemeType current,
  }) {
    final isSelected = type == current;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      tileColor: isSelected ? color.withValues(alpha: 0.15) : null,
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: isSelected ? Icon(Icons.check, color: color) : null,
      onTap: () {
        ref.read(financeProvider.notifier).setThemeType(type);
        Navigator.of(ctx).pop();
      },
    );
  }

  void _showCurrencySelector(BuildContext context, WidgetRef ref, CurrencyEntity current) {
    final colors = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Moneda de la Aplicación', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Selecciona con qué divisa quieres operar y calcular presupuestos:', style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 16),
              ...availableCurrencies.map((c) {
                final isSelected = c.code == current.code;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  tileColor: isSelected ? colors.primary.withValues(alpha: 0.15) : null,
                  leading: CircleAvatar(
                    backgroundColor: isSelected ? colors.primary : Colors.grey.withValues(alpha: 0.2),
                    child: Text(c.code, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.black87)),
                  ),
                  title: Text(c.name, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  trailing: Text(c.symbol, style: TextStyle(color: isSelected ? colors.primary : Colors.grey, fontWeight: FontWeight.bold)),
                  onTap: () {
                    ref.read(financeProvider.notifier).setCurrency(c);
                    Navigator.of(ctx).pop();
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showExportSuccessDialog(BuildContext context, String format) {
    final colors = AppColors.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success),
            const SizedBox(width: 8),
            Text('Reporte $format Generado', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Text('Tu reporte contable en formato $format ha sido exportado exitosamente con todas tus transacciones y presupuestos.'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: colors.primary),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Entendido', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmationDialog(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error),
            SizedBox(width: 8),
            Text('Reiniciar Datos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: const Text(
          '¿Estás seguro de que deseas borrar todos los movimientos, metas y presupuestos? Esta acción dejará la aplicación en 0 y no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              ref.read(financeProvider.notifier).updateMonthlyBudget(0.0);
              for (final t in ref.read(financeProvider).transactions) {
                ref.read(financeProvider.notifier).deleteTransaction(t.id);
              }
              for (final b in ref.read(financeProvider).categoryBudgets) {
                ref.read(financeProvider.notifier).deleteCategoryBudget(b.categoryId);
              }
              for (final g in ref.read(financeProvider).savingGoals) {
                ref.read(financeProvider.notifier).deleteSavingGoal(g.id);
              }
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Aplicación reiniciada en 0 con éxito')),
              );
            },
            child: const Text('Reiniciar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeProvider);
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String themeLabel;
    switch (state.currentTheme) {
      case AppThemeType.light:
        themeLabel = 'Modo Claro Minimal';
        break;
      case AppThemeType.emerald:
        themeLabel = 'Esmeralda Neón (Emerald)';
        break;
      case AppThemeType.purple:
        themeLabel = 'Púrpura Galáctico (Royal Purple)';
        break;
      case AppThemeType.dark:
        themeLabel = 'Modo Oscuro Royal';
        break;
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Configuración y Ajustes', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner UFinance PRO
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: colors.gradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.workspace_premium, color: Colors.white, size: 36),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.isPremium ? 'Membresía UFinance PRO Activa' : 'Desbloquea UFinance PRO',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.isPremium 
                            ? 'Tienes acceso ilimitado a presupuestos avanzados y reportes'
                            : 'Múltiples cuentas, exportación contable ilimitada y sin anuncios',
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: colors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    ref.read(financeProvider.notifier).togglePremium();
                  },
                  child: Text(state.isPremium ? 'ACTIVO' : 'UPGRADE', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sección de Apariencia y Temas
          const Text('Apariencia y Visualización', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildSettingsTile(
            context: context,
            icon: Icons.palette_outlined,
            title: 'Tema de la Aplicación',
            subtitle: '$themeLabel (4 temas disponibles)',
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () => _showThemeSelector(context, ref, state.currentTheme),
          ),
          const SizedBox(height: 16),

          // Sección de Preferencias Financieras
          const Text('Preferencias Financieras', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildSettingsTile(
            context: context,
            icon: Icons.currency_exchange,
            title: 'Tipo de Moneda Principal',
            subtitle: '${state.selectedCurrency.name} (${state.selectedCurrency.symbol})',
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () => _showCurrencySelector(context, ref, state.selectedCurrency),
          ),
          const SizedBox(height: 16),

          // Sección de Exportación y Datos
          const Text('Datos y Reportes', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildSettingsTile(
            context: context,
            icon: Icons.file_download_outlined,
            title: 'Exportar Reporte (Excel / PDF)',
            subtitle: 'Descarga un resumen de todos tus movimientos',
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () => _showExportSuccessDialog(context, 'Excel & PDF'),
          ),
          _buildSettingsTile(
            context: context,
            icon: Icons.delete_sweep_outlined,
            title: 'Reiniciar Todos los Datos a 0',
            subtitle: 'Eliminar movimientos y volver a empezar desde cero',
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () => _showResetConfirmationDialog(context, ref),
          ),
          const SizedBox(height: 24),

          // Versión de la app
          Center(
            child: Text(
              'UFinance v1.0.0 • Offline First',
              style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: isDark ? colors.primary.withValues(alpha: 0.1) : const Color(0xFFE2E8F0)),
          ),
          leading: Icon(icon, color: colors.primary, size: 22),
          title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
          subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          trailing: trailing,
          onTap: onTap,
        ),
      ),
    );
  }
}
