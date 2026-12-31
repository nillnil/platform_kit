# PlatformKit Gallery

展示 `platform_kit` 的交互示例，使用仓库根的 pub workspace 本地解析四个发布包。Gallery 页面只使用语义组件、Flutter 基础布局组件和宿主路由，不直接判断当前是 Material 还是 Cupertino：

- 8 个控件：按钮、图标按钮、文本输入框、开关、滑杆、复选框、活动指示器与应用栏；
- 2 个弹层：`showPlatformDialog`、`showPlatformActionSheet`，含禁用操作、返回值与 `barrierDismissible` 交互；
- `PlatformApp` 与 `PlatformHost` 两种接入方式；
- `overrides` 定制：同一个按钮同时声明 `MaterialButtonOptions` 与 `CupertinoButtonOptions`，展示 `transform` 与 `build`；
- `PlatformAppBar` 与 Material / Cupertino 原生页面骨架配合；
- 打开一个 kit 原生组件构成的详情页，返回后保留输入内容；
- 输入校验、loading、禁用态与本地化参数。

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

- 不传参数时，Gallery 按各 kit 的 `supports()` 匹配当前平台（Web 跟随浏览器宿主系统）。
- `PLATFORM_KIT_PREVIEW=material` 或 `cupertino`：强制预览对应 kit，便于在同一个设备上比较两种形态。
- `PLATFORM_KIT_USE_HOST=true`：保留 `MaterialApp`，在 `home` 中通过 `PlatformHost` 包裹页面；默认使用 `PlatformApp`。
- `web/` 是已配置标题、主题色与中文描述的 Web 平台脚手架；部署前仍需构建。

## 部署到 Nginx

`web/` 只是构建模板，不能直接放到 Nginx；它不包含 `flutter_bootstrap.js`、`main.dart.js`、`assets/` 等编译产物。请先执行 `flutter build web --release`，然后复制整个 `build/web/` 目录的内容到站点目录。

如果 Gallery 挂在子路径（例如 `https://example.com/gallery/`），必须把 `--base-href` 设置为该子路径，并保留首尾斜杠：

```powershell
flutter build web --release --base-href /gallery/
```

将 `build/web/` 下的全部文件（包括 `index.html`、`flutter_bootstrap.js`、`main.dart.js`、`assets/`、`canvaskit/`、`icons/` 等）复制到 Nginx 的 `/gallery/` 目录。例如站点根为 `C:\nginx\html`：

```powershell
# 将 build\web 的内容覆盖到已有的 /gallery 目录（不会多套一层 web 目录）
Copy-Item -Path build\web\* -Destination C:\nginx\html\gallery -Recurse -Force
```

Nginx 示例：

```nginx
location /gallery/ {
    try_files $uri $uri/ /gallery/index.html;
}
```

浏览器可能缓存旧页面或 Service Worker；替换文件后执行一次强制刷新（Ctrl+F5）再验证。若部署在域名根路径 `/`，使用默认命令 `flutter build web --release` 即可，不需要 `--base-href`。

## 测试

Widget 测试位于 `test/gallery_test.dart`：

```powershell
flutter test examples/gallery
```

测试覆盖 Material 与 Cupertino 分支的控件交互、复选框、`overrides` 标签改写、弹层返回值、`PlatformHost` 嵌入两种 kit、应用栏，以及 kit 原生详情路由与输入状态保留。
