# PlatformKit Gallery

展示 `platform_kit` 的交互示例，使用仓库根的 pub workspace 本地解析四个发布包。Gallery 页面只使用语义组件、Flutter 基础布局组件和宿主路由，不直接判断当前是 Material 还是 Cupertino：

- 6 个控件：按钮、图标按钮、文本输入框、开关、滑杆、活动指示器；
- 2 个弹层：`showPlatformDialog`、`showPlatformActionSheet`，含禁用操作、返回值与 `barrierDismissible` 交互；
- `PlatformApp` 与 `PlatformHost` 两种接入方式；
- 打开一个 kit 原生组件构成的详情页，返回后保留输入内容；
- 输入校验、loading、禁用态、主题与本地化参数。

## 运行

先在仓库根解析 workspace：

```powershell
cd ../..
flutter pub get
cd examples/gallery
```

然后运行或构建：

```powershell
flutter run -d chrome
flutter run -d chrome --dart-define=PLATFORM_KIT_PREVIEW=cupertino
flutter run -d chrome --dart-define=PLATFORM_KIT_PREVIEW=material
flutter run -d chrome --dart-define=PLATFORM_KIT_USE_HOST=true
flutter build web --release
```

- 不传参数时，Gallery 按当前平台预设选择 kit（Web 跟随浏览器宿主系统）。
- `PLATFORM_KIT_PREVIEW=material` 或 `cupertino`：强制预览对应 kit，便于在同一个设备上比较两种形态。
- `PLATFORM_KIT_USE_HOST=true`：保留 `MaterialApp`，在 `builder` 中通过 `PlatformHost` 接入；默认使用 `PlatformApp`。
- `web/` 是 Flutter 生成的 Web 平台脚手架；构建与测试时无需改动。

## 测试

Widget 测试位于 `test/gallery_test.dart`：

```powershell
flutter test examples/gallery
```

测试覆盖默认 Material 分支的弹层返回值、Cupertino 预览分支的弹层、`PlatformHost` 嵌入两种 kit，以及 kit 原生详情路由与输入状态保留。
