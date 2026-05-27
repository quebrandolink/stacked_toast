# Stacked Toast

![Stacked Toast Showcase](https://raw.githubusercontent.com/lportals/portal_labs/main/docs/gifs/interaction_toast.gif)

Toasts que chegam pelo topo e se empilham em profundidade quando múltiplas notificações estão ativas, com animações spring e estética refinada.

---

## Recursos

- **Sem widget na árvore** — `StackedToast.show(context, ...)` funciona de qualquer lugar, como o `ScaffoldMessenger`
- **Efeito de pilha 3D** — toasts anteriores recuam com escala e opacidade para destacar o ativo
- **Animações spring** — entrada e saída com física configurável (`SpringDescription`)
- **5 tipos prontos** — `info`, `success`, `warning`, `error`, `custom`
- **Builder livre** — propriedade `builder` para layout 100% personalizado mantendo a física de pilha
- **Customização granular** — ícone, cores, tipografia e bordas por toast ou globalmente via `StackedToastStyle`
- **Ações interativas** — botão configurável com callback (`actionLabel` / `onAction`)
- **Swipe para dispensar** — arrasto para cima no toast frontal com haptic feedback
- **Dispensa programática** — `StackedToast.dismiss(id)` e `StackedToast.dismissAll()`

---

## Instalação

```yaml
dependencies:
  stacked_toast:
    path: ../  # ou a versão publicada no pub.dev
```

---

## Uso rápido

Não é necessário nenhum widget na árvore. Basta um `BuildContext` descendente do `MaterialApp`:

```dart
StackedToast.show(
  context,
  StackedToastItem(
    id: 'save_ok',
    title: 'Salvo',
    message: 'Suas alterações foram salvas.',
    type: StackedToastType.success,
  ),
);
```

---

## Tipos disponíveis

| Tipo | Cor padrão | Ícone padrão |
|---|---|---|
| `StackedToastType.info` | Azul `#007AFF` | `info_outline_rounded` |
| `StackedToastType.success` | Verde `#34C759` | `check_circle_outline_rounded` |
| `StackedToastType.warning` | Laranja `#FF9500` | `shield_outlined` |
| `StackedToastType.error` | Vermelho `#FF3B30` | `error_outline_rounded` |
| `StackedToastType.custom` | Escuro `#1C1C1E` | `notifications_none_rounded` |

```dart
// Info
StackedToast.show(context, StackedToastItem(id: '1', title: 'Info', message: '...', type: StackedToastType.info));

// Sucesso
StackedToast.show(context, StackedToastItem(id: '2', title: 'Salvo', message: '...', type: StackedToastType.success));

// Aviso
StackedToast.show(context, StackedToastItem(id: '3', title: 'Atenção', message: '...', type: StackedToastType.warning));

// Erro
StackedToast.show(context, StackedToastItem(id: '4', title: 'Falha', message: '...', type: StackedToastType.error));

// Custom — cor e ícone livres
StackedToast.show(context, StackedToastItem(
  id: '5',
  title: 'Nova mensagem',
  message: 'Você tem 3 notificações.',
  type: StackedToastType.custom,
  primaryColor: const Color(0xFF5856D6),
  icon: Icons.mark_chat_unread_outlined,
));
```

---

## Ações e dispensa

```dart
// Toast com botão de ação
StackedToast.show(context, StackedToastItem(
  id: 'delete_1',
  title: 'Item excluído',
  message: 'O item foi removido da lista.',
  type: StackedToastType.error,
  duration: const Duration(seconds: 5),
  actionLabel: 'Desfazer',
  onAction: () => restoreItem(),
));

// Dispensar por ID
StackedToast.dismiss('delete_1');

// Dispensar todos
StackedToast.dismissAll();
```

---

## Builder personalizado

Use `builder` para layout totalmente livre. A física de pilha e as animações são herdadas automaticamente.

```dart
StackedToast.show(context, StackedToastItem(
  id: 'custom_1',
  title: '',
  message: '',
  duration: const Duration(seconds: 4),
  builder: (context, onClose) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFF1C1C1E),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Row(
      children: [
        const Icon(Icons.rocket_launch_rounded, color: Colors.white),
        const SizedBox(width: 12),
        const Expanded(child: Text('Layout livre!', style: TextStyle(color: Colors.white))),
        GestureDetector(onTap: onClose, child: const Icon(Icons.close, color: Colors.white54)),
      ],
    ),
  ),
));
```

---

## Estilo global

Passe `style` no `show()` para configurar a pilha:

```dart
StackedToast.show(
  context,
  item,
  style: StackedToastStyle(
    topMargin: 16.0,           // distância abaixo da safe area
    horizontalPadding: 16.0,   // margem lateral
    maxStackedItems: 3,        // máximo visível em pilha
    stackOffset: 12.0,         // deslocamento vertical entre itens empilhados
    stackScaleFactor: 0.05,    // redução de escala por nível de profundidade
    borderRadius: BorderRadius.circular(24),
    shadows: [BoxShadow(color: Color(0x20000000), blurRadius: 24, offset: Offset(0, 12))],
    spring: SpringDescription(mass: 1.0, stiffness: 200, damping: 22),
  ),
);
```

---

## API legada (widget na árvore)

A abordagem original ainda é suportada e útil quando você quer um stack de toasts em uma região específica da tela:

```dart
// 1. Instancie o controller
final _controller = StackedToastController();

// 2. Coloque o widget onde quiser na árvore
StackedToastInteraction(
  controller: _controller,
  style: StackedToastStyle(topMargin: 10.0),
)

// 3. Dispare toasts via controller
_controller.show(StackedToastItem(
  id: 'w1',
  title: 'Notificação',
  message: 'Exibida dentro do widget.',
  type: StackedToastType.info,
));
```

---

## Referência — `StackedToastItem`

| Propriedade | Tipo | Padrão | Descrição |
|---|---|---|---|
| `id` | `String` | obrigatório | Identificador único |
| `title` | `String` | `''` | Título principal |
| `message` | `String` | `''` | Mensagem secundária |
| `type` | `StackedToastType` | `info` | Tema de cor e ícone |
| `duration` | `Duration` | 2s | Tempo até auto-dispensar |
| `actionLabel` | `String` | `'Close'` | Texto do botão de ação |
| `onAction` | `VoidCallback?` | `null` | Callback do botão |
| `icon` | `IconData?` | `null` | Ícone customizado |
| `primaryColor` | `Color?` | `null` | Cor primária override |
| `backgroundColor` | `Color?` | `null` | Cor de fundo override |
| `titleTextStyle` | `TextStyle?` | `null` | Estilo do título |
| `messageTextStyle` | `TextStyle?` | `null` | Estilo da mensagem |
| `actionTextStyle` | `TextStyle?` | `null` | Estilo do botão |
| `borderRadius` | `BorderRadius?` | `null` | Bordas do card |
| `builder` | `Widget Function(BuildContext, VoidCallback)?` | `null` | Layout totalmente livre |
