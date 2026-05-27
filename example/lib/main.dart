import 'package:flutter/material.dart';
import 'package:stacked_toast/stacked_toast.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stacked Toast Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF007AFF)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F2F7),
      ),
      home: const ExamplePage(),
    );
  }
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  int _toastCounter = 0;

  String _nextId() => 'toast_${++_toastCounter}';

  // ── Tipos padrão ──────────────────────────────────────────────────────────

  void _showInfo() => StackedToast.show(
        context,
        StackedToastItem(
          id: _nextId(),
          title: 'Informação',
          message: 'Aqui vai uma mensagem informativa para o usuário.',
          type: StackedToastType.info,
        ),
      );

  void _showSuccess() => StackedToast.show(
        context,
        StackedToastItem(
          id: _nextId(),
          title: 'Salvo com sucesso',
          message: 'Suas alterações foram salvas corretamente.',
          type: StackedToastType.success,
        ),
      );

  void _showWarning() => StackedToast.show(
        context,
        StackedToastItem(
          id: _nextId(),
          title: 'Atenção',
          message: 'Esta ação pode afetar outros registros do sistema.',
          type: StackedToastType.warning,
        ),
      );

  void _showError() => StackedToast.show(
        context,
        StackedToastItem(
          id: _nextId(),
          title: 'Falha na operação',
          message: 'Não foi possível completar. Tente novamente.',
          type: StackedToastType.error,
        ),
      );

  void _showCustom() => StackedToast.show(
        context,
        StackedToastItem(
          id: _nextId(),
          title: 'Nova mensagem',
          message: 'Você tem 3 notificações não lidas.',
          type: StackedToastType.custom,
          primaryColor: const Color(0xFF5856D6),
          icon: Icons.mark_chat_unread_outlined,
          actionLabel: 'Ver',
          onAction: () => debugPrint('Ação custom executada'),
        ),
      );

  // ── Custom builder ────────────────────────────────────────────────────────

  void _showBuilder() => StackedToast.show(
        context,
        StackedToastItem(
          id: _nextId(),
          title: '',
          message: '',
          duration: const Duration(seconds: 4),
          builder: _buildDarkToast,
        ),
      );

  Widget _buildDarkToast(BuildContext ctx, VoidCallback onClose) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1C1C1E), Color(0xFF3A3A3C)]),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 32, offset: Offset(0, 16))],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: const Color(0xFF5856D6), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Builder personalizado', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                SizedBox(height: 2),
                Text('Layout 100% livre via builder.', style: TextStyle(color: Color(0xFF8E8E93), fontSize: 13)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: const Icon(Icons.close_rounded, color: Color(0xFF8E8E93), size: 20),
          ),
        ],
      ),
    );
  }

  // ── Empilhamento ──────────────────────────────────────────────────────────

  void _showStack() {
    StackedToast.show(context, StackedToastItem(id: _nextId(), title: 'Toast 1', message: 'Primeiro da pilha.', type: StackedToastType.info));
    StackedToast.show(context, StackedToastItem(id: _nextId(), title: 'Toast 2', message: 'Segundo da pilha.', type: StackedToastType.success));
    StackedToast.show(context, StackedToastItem(id: _nextId(), title: 'Toast 3', message: 'Terceiro da pilha.', type: StackedToastType.warning));
  }

  // ── Controle programático ─────────────────────────────────────────────────

  void _showUndo() {
    final id = _nextId();
    StackedToast.show(
      context,
      StackedToastItem(
        id: id,
        title: 'Item excluído',
        message: 'O item foi removido da lista.',
        type: StackedToastType.error,
        duration: const Duration(seconds: 5),
        actionLabel: 'Desfazer',
        onAction: () => debugPrint('Desfazer clicado — id: $id'),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            _SectionHeader('Tipos padrão — StackedToast.show()'),
            _ToastButton(label: 'Info', color: const Color(0xFF007AFF), icon: Icons.info_outline_rounded, onTap: _showInfo),
            _ToastButton(label: 'Sucesso', color: const Color(0xFF34C759), icon: Icons.check_circle_outline_rounded, onTap: _showSuccess),
            _ToastButton(label: 'Aviso', color: const Color(0xFFFF9500), icon: Icons.shield_outlined, onTap: _showWarning),
            _ToastButton(label: 'Erro', color: const Color(0xFFFF3B30), icon: Icons.error_outline_rounded, onTap: _showError),
            _ToastButton(label: 'Custom (cor + ícone)', color: const Color(0xFF5856D6), icon: Icons.notifications_none_rounded, onTap: _showCustom),
            const SizedBox(height: 8),
            _SectionHeader('Custom builder (layout livre)'),
            _ToastButton(label: 'Toast com builder', color: const Color(0xFF1C1C1E), icon: Icons.code_rounded, onTap: _showBuilder),
            const SizedBox(height: 8),
            _SectionHeader('Empilhamento'),
            _ToastButton(label: 'Empilhar 3 toasts', color: const Color(0xFF007AFF), icon: Icons.layers_outlined, onTap: _showStack),
            const SizedBox(height: 8),
            _SectionHeader('Controle programático'),
            _ToastButton(label: 'Toast com ação "Desfazer"', color: const Color(0xFF34C759), icon: Icons.undo_rounded, onTap: _showUndo),
            _ToastButton(label: 'Dispensar todos', color: const Color(0xFFFF3B30), icon: Icons.clear_all_rounded, onTap: StackedToast.dismissAll),
            const SizedBox(height: 8),
            _SectionHeader('API legada (widget na árvore)'),
            const _LegacyExample(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Seção legada — StackedToastInteraction + StackedToastController
// ---------------------------------------------------------------------------

class _LegacyExample extends StatefulWidget {
  const _LegacyExample();

  @override
  State<_LegacyExample> createState() => _LegacyExampleState();
}

class _LegacyExampleState extends State<_LegacyExample> {
  final _controller = StackedToastController();
  int _counter = 0;

  void _showLegacyToast() => _controller.show(
        StackedToastItem(
          id: 'legacy_${++_counter}',
          title: 'Widget controller',
          message: 'Exibido via StackedToastInteraction na árvore.',
          type: StackedToastType.custom,
          primaryColor: const Color(0xFF5856D6),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Stack(
        children: [
          StackedToastInteraction(
            controller: _controller,
            style: const StackedToastStyle(topMargin: 0, horizontalPadding: 0),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _ToastButton(
              label: 'Via StackedToastController',
              color: const Color(0xFF5856D6),
              icon: Icons.widgets_outlined,
              onTap: _showLegacyToast,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets auxiliares
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF8E8E93), letterSpacing: 0.2),
      ),
    );
  }
}

class _ToastButton extends StatelessWidget {
  const _ToastButton({required this.label, required this.color, required this.icon, required this.onTap});
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1C1C1E))),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFAEAEB2), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
