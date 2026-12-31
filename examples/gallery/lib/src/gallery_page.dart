import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageRoute, CupertinoPageScaffold;
import 'package:material_ui/material_ui.dart' show MaterialPageRoute, Scaffold;
import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final TextEditingController _nameController = TextEditingController();

  bool _notificationsEnabled = true;
  bool _subscribed = false;
  double _progress = 0.4;
  String? _nameError;
  String _lastResult = '尚未操作';
  bool _saving = false;
  bool _iconBusy = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _record(String message) {
    setState(() => _lastResult = message);
  }

  Future<void> _simulateSave() async {
    if (_saving) {
      return;
    }
    setState(() {
      _saving = true;
      _lastResult = '正在保存…';
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _lastResult = '保存完成';
    });
  }

  Future<void> _simulateIconAction() async {
    if (_iconBusy) {
      return;
    }
    setState(() {
      _iconBusy = true;
      _lastResult = '正在同步…';
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) {
      return;
    }
    setState(() {
      _iconBusy = false;
      _lastResult = '同步完成';
    });
  }

  void _onNameChanged(String value) {
    setState(() {
      _nameError = value.isEmpty || value.length >= 2 ? null : '至少输入 2 个字符';
      _lastResult = value.isEmpty ? '昵称已清空' : '昵称：$value';
    });
  }

  Future<void> _openConfirmDialog() async {
    final bool? confirmed = await showPlatformDialog<bool>(
      context: context,
      title: '删除草稿？',
      message: '删除后无法恢复，请确认是否继续。',
      actions: const <PlatformAction<bool>>[
        PlatformAction<bool>(
          label: '再想想',
          value: false,
          role: PlatformActionRole.cancel,
        ),
        PlatformAction<bool>(
          label: '删除',
          value: true,
          role: PlatformActionRole.destructive,
        ),
      ],
    );
    if (!mounted) {
      return;
    }
    _record(confirmed == true ? '对话框：已确认删除' : '对话框：已取消');
  }

  Future<void> _openBlockingDialog() async {
    final bool? acknowledged = await showPlatformDialog<bool>(
      context: context,
      title: '不可点遮罩关闭',
      message: '此弹窗需要点击“我知道了”关闭。',
      barrierDismissible: false,
      actions: const <PlatformAction<bool>>[
        PlatformAction<bool>(
          label: '我知道了',
          value: true,
          role: PlatformActionRole.primary,
        ),
      ],
    );
    if (!mounted) {
      return;
    }
    _record(acknowledged == true ? '对话框：已确认提示' : '对话框：未选择');
  }

  Future<void> _openActionSheet() async {
    final String? chosen = await showPlatformActionSheet<String>(
      context: context,
      title: '选择分享方式',
      message: '这里演示操作面板的标题、说明与不同语义角色。',
      actions: const <PlatformAction<String>>[
        PlatformAction<String>(label: '复制链接', value: 'copy'),
        PlatformAction<String>(
          label: '保存到相册（暂不可用）',
          value: 'save',
          enabled: false,
        ),
        PlatformAction<String>(
          label: '使用系统分享',
          value: 'share',
          role: PlatformActionRole.primary,
        ),
        PlatformAction<String>(label: '取消', role: PlatformActionRole.cancel),
      ],
    );
    if (!mounted) {
      return;
    }
    _record(switch (chosen) {
      'copy' => '操作面板：复制链接',
      'share' => '操作面板：使用系统分享',
      _ => '操作面板：已取消',
    });
  }

  void _openDetailPage() {
    final bool useCupertino =
        PlatformKitScope.of(context).id == PlatformKitIds.cupertino;
    Navigator.of(context).push<void>(
      useCupertino
          ? CupertinoPageRoute<void>(
              builder: (BuildContext context) => const GalleryDetailPage(),
            )
          : MaterialPageRoute<void>(
              builder: (BuildContext context) => const GalleryDetailPage(),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color baseColor =
        DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000);
    final Color mutedColor = baseColor.withValues(alpha: 0.62);
    final String kitId = PlatformKitScope.of(context).diagnosticName;

    return _GalleryShell(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
              children: <Widget>[
                Text(
                  '组件与交互演示',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: baseColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '一套语义组件，由当前平台选择 Material 或 Cupertino 实现。',
                  style: TextStyle(fontSize: 15, color: mutedColor),
                ),
                const SizedBox(height: 4),
                Text(
                  '当前语言：${Localizations.localeOf(context)}',
                  style: TextStyle(fontSize: 13, color: mutedColor),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: baseColor.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Text(
                      '当前 kit：$kitId',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: baseColor.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Text(
                    '最近结果：$_lastResult',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: baseColor,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _Section(
                  title: '按钮',
                  subtitle: '四种语义变体，以及尺寸、加载、禁用、图标与全宽布局。',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: <Widget>[
                          PlatformButton(
                            label: '主要操作',
                            leading: const _Glyph('+'),
                            onPressed: () => _record('点击了主要按钮'),
                          ),
                          PlatformButton(
                            label: '次要操作',
                            variant: PlatformButtonVariant.secondary,
                            trailing: const _Glyph('→'),
                            onPressed: () => _record('点击了次要按钮'),
                          ),
                          PlatformButton(
                            label: '文字操作',
                            variant: PlatformButtonVariant.plain,
                            onPressed: () => _record('点击了文字按钮'),
                          ),
                          PlatformButton(
                            label: '删除',
                            variant: PlatformButtonVariant.destructive,
                            onPressed: _openConfirmDialog,
                          ),
                          PlatformButton(
                            label: '小号',
                            size: PlatformControlSize.small,
                            variant: PlatformButtonVariant.secondary,
                            onPressed: () => _record('点击了小号按钮'),
                          ),
                          PlatformButton(
                            label: '大号',
                            size: PlatformControlSize.large,
                            onPressed: () => _record('点击了大号按钮'),
                          ),
                          PlatformButton(
                            label: _saving ? '保存中…' : '保存（加载状态）',
                            loading: _saving,
                            onPressed: _simulateSave,
                          ),
                          const PlatformButton(label: '禁用状态', onPressed: null),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PlatformButton(
                        label: '全宽按钮',
                        variant: PlatformButtonVariant.secondary,
                        expand: true,
                        onPressed: _openConfirmDialog,
                      ),
                    ],
                  ),
                ),
                _Section(
                  title: '图标按钮',
                  subtitle: '图标按钮复用同一组语义变体，并可展示加载状态。',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      PlatformIconButton(
                        label: '收藏',
                        icon: const _Glyph('★'),
                        variant: PlatformButtonVariant.primary,
                        onPressed: () => _record('点击了收藏'),
                      ),
                      PlatformIconButton(
                        label: '更多',
                        icon: const _Glyph('…'),
                        variant: PlatformButtonVariant.secondary,
                        onPressed: () => _record('点击了更多'),
                      ),
                      PlatformIconButton(
                        label: '信息',
                        icon: const _Glyph('i'),
                        variant: PlatformButtonVariant.plain,
                        onPressed: () => _record('点击了信息'),
                      ),
                      PlatformIconButton(
                        label: '移除',
                        icon: const _Glyph('×'),
                        variant: PlatformButtonVariant.destructive,
                        onPressed: () => _record('点击了移除'),
                      ),
                      PlatformIconButton(
                        label: '同步',
                        icon: const _Glyph('↻'),
                        loading: _iconBusy,
                        onPressed: _simulateIconAction,
                      ),
                      const PlatformIconButton(
                        label: '禁用的图标按钮',
                        icon: _Glyph('×'),
                        variant: PlatformButtonVariant.secondary,
                        onPressed: null,
                      ),
                    ],
                  ),
                ),
                _Section(
                  title: '文本输入',
                  subtitle: '外部控制器由页面管理；省略控制器时由组件自动管理。',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      PlatformTextField(
                        controller: _nameController,
                        label: '昵称',
                        hintText: '至少输入 2 个字符',
                        errorText: _nameError,
                        textInputAction: TextInputAction.done,
                        onChanged: _onNameChanged,
                      ),
                      const SizedBox(height: 16),
                      const PlatformTextField(
                        label: '只读输入框',
                        hintText: '只读状态',
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      const PlatformTextField(
                        label: '禁用的输入框',
                        hintText: '暂时不可编辑',
                        enabled: false,
                      ),
                    ],
                  ),
                ),
                _Section(
                  title: '开关与滑块',
                  subtitle: '状态由页面持有，控件只负责发出语义化的变化事件。',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '启用通知',
                              style: TextStyle(fontSize: 16, color: baseColor),
                            ),
                          ),
                          PlatformSwitch(
                            value: _notificationsEnabled,
                            semanticLabel: '启用通知',
                            onChanged: (bool value) {
                              setState(() {
                                _notificationsEnabled = value;
                                _lastResult = '通知：${value ? '已开启' : '已关闭'}';
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '上传进度',
                              style: TextStyle(fontSize: 16, color: baseColor),
                            ),
                          ),
                          Text(
                            '${(_progress * 100).round()}%',
                            style: TextStyle(color: mutedColor),
                          ),
                        ],
                      ),
                      PlatformSlider(
                        value: _progress,
                        min: 0,
                        max: 1,
                        divisions: 10,
                        semanticLabel: '上传进度',
                        onChanged: (double value) {
                          setState(() => _progress = value);
                        },
                        onChangeEnd: (double value) {
                          _record('进度：${(value * 100).round()}%');
                        },
                      ),
                    ],
                  ),
                ),
                _Section(
                  title: '复选框',
                  subtitle: '支持普通与三态值，状态由页面持有并通过 onChanged 更新。',
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '订阅更新',
                          style: TextStyle(fontSize: 16, color: baseColor),
                        ),
                      ),
                      PlatformCheckbox(
                        value: _subscribed,
                        semanticLabel: '订阅更新',
                        onChanged: (bool? value) {
                          setState(() {
                            _subscribed = value ?? false;
                            _lastResult = '订阅：${_subscribed ? '已开启' : '已关闭'}';
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const _Section(
                  title: '加载指示器',
                  subtitle: '小号、中号与大号三档尺寸。',
                  child: Row(
                    children: <Widget>[
                      PlatformActivityIndicator(
                        size: PlatformControlSize.small,
                        semanticLabel: '小号加载中',
                      ),
                      SizedBox(width: 24),
                      PlatformActivityIndicator(
                        size: PlatformControlSize.medium,
                        semanticLabel: '中号加载中',
                      ),
                      SizedBox(width: 24),
                      PlatformActivityIndicator(
                        size: PlatformControlSize.large,
                        semanticLabel: '大号加载中',
                      ),
                    ],
                  ),
                ),
                _Section(
                  title: '页面导航',
                  subtitle: '通过当前 kit 对应的原生路由压入详情页，返回后保留本页状态。',
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: PlatformButton(
                      label: '打开详情页',
                      variant: PlatformButtonVariant.secondary,
                      onPressed: _openDetailPage,
                    ),
                  ),
                ),
                _Section(
                  title: 'overrides 自定义',
                  subtitle: '传入与当前 kit 匹配的 Options；先执行 transform 改写 Spec，再由 build 包裹默认实现。',
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: PlatformButton(
                      label: '自定义按钮',
                      variant: PlatformButtonVariant.secondary,
                      onPressed: () => _record('点击了自定义按钮'),
                      overrides: <Object>[
                        MaterialButtonOptions(
                          transform: (PlatformButtonSpec spec) =>
                              spec.copyWith(label: '${spec.label} · Material'),
                          build:
                              (
                                BuildContext context,
                                PlatformButtonSpec spec,
                                Widget defaultButton,
                              ) {
                                return DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF1E88E5),
                                      width: 2,
                                    ),
                                  ),
                                  child: defaultButton,
                                );
                              },
                        ),
                        CupertinoButtonOptions(
                          transform: (PlatformButtonSpec spec) =>
                              spec.copyWith(label: '${spec.label} · Cupertino'),
                        ),
                      ],
                    ),
                  ),
                ),
                _Section(
                  title: '对话框与操作面板',
                  subtitle: '弹层返回被选动作的值；取消或关闭时返回 null。',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      PlatformButton(
                        label: '确认对话框',
                        onPressed: _openConfirmDialog,
                      ),
                      PlatformButton(
                        label: '操作面板',
                        variant: PlatformButtonVariant.secondary,
                        onPressed: _openActionSheet,
                      ),
                      PlatformButton(
                        label: '不可点遮罩关闭',
                        variant: PlatformButtonVariant.plain,
                        onPressed: _openBlockingDialog,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '提示：在桌面端可用 --dart-define=PLATFORM_KIT_PREVIEW=cupertino '
                  '或 material 预览另一套原生形态；使用 '
                  '--dart-define=PLATFORM_KIT_USE_HOST=true 可切换为 PlatformHost '
                  '接入现有宿主。',
                  style: TextStyle(fontSize: 12, color: mutedColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryShell extends StatelessWidget {
  const _GalleryShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool useCupertino =
        PlatformKitScope.of(context).id == PlatformKitIds.cupertino;
    final PlatformAppBar appBar = PlatformAppBar(
      title: 'PlatformKit Gallery',
      automaticallyImplyLeading: false,
      preferredHeight: useCupertino ? 44 : 56,
    );
    if (useCupertino) {
      return CupertinoPageScaffold(navigationBar: appBar, child: child);
    }
    return Scaffold(appBar: appBar, body: child);
  }
}

class GalleryDetailPage extends StatelessWidget {
  const GalleryDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Color baseColor =
        DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Gallery 详情页',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: baseColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '当前 kit：${PlatformKitScope.of(context).diagnosticName}',
                style: TextStyle(
                  fontSize: 14,
                  color: baseColor.withValues(alpha: 0.62),
                ),
              ),
              const SizedBox(height: 20),
              PlatformButton(
                label: '返回 Gallery',
                variant: PlatformButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Color baseColor =
        DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: baseColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: baseColor.withValues(alpha: 0.62),
            ),
          ),
          const SizedBox(height: 16),
          child,
          const SizedBox(height: 20),
          Container(height: 1, color: baseColor.withValues(alpha: 0.12)),
        ],
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    );
  }
}
