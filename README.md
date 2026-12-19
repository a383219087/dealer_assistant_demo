# 金鱼塘二手车交易管理系统（JCTS）

**JinYuTang Used Car Trading Management System** · 简称 **JCTS**

品牌标识见 [`assets/brand/`](assets/brand/)：圆形金鱼+车标图标、横版中英文 lockup。

可运行的二期收费助手原型。含一期发车 / 找车 / 车况，以及客户跟进、交车清单、让价审批、收购成本卡。全部本地假数据。

## 在线演示

推送到 `main` 后，GitHub Actions 会自动构建并发布到 Pages：

**https://a383219087.github.io/dealer_assistant_demo/**

首次需在仓库 **Settings → Pages → Build and deployment → Source** 选择 **GitHub Actions**。

## 启动

```bash
cd /Volumes/cqj-apfs/ai_workspace/dealer_assistant_demo
flutter pub get
flutter run
```

### PC 浏览器演示（推荐）

```bash
flutter run -d chrome
```

或先构建再本地打开：

```bash
flutter build web --base-href /dealer_assistant_demo/
# 任选一种静态服务，例如：
cd build/web && python3 -m http.server 8080
# 浏览器打开 http://localhost:8080
```

宽屏（≥900px）为左侧导航 + 居中内容；窄屏仍为底部 Tab。无后端。  
Web 已内置 `NotoSansSC` 中文字体（CanvasKit 默认不含中文，否则会显示方框）。

## 四个 Tab

1. **今日**：顶部「跟 AI 助手聊天」入口 + 待办
2. **车源**：本店库存、车况汇总、讲车与分享、申请让价
3. **AI 聊天**：直接对话；快捷芯片发车/找车/物流/收购/收价；也可自由输入
4. **管店**：经营报表、客户、收购线索（顶部可配置关注条件，本地保存；进 AI 自动汇总匹配/性价比/距离三类车源）、交车、物流追踪、审批、成本卡

其它页右下角有 **跟 AI 聊** 浮动按钮，一点进聊天。

## 演示脚本

1. 助手 → 一句话发车 → 示例句 → 示例照片 → 接受 18.6 万 → 勾检测 → 支付成功  
2. 助手 → 找车 → `21年奔驰GLE，不要事故车` → 不满意 → 发布求购  
3. 今日 → 客户标记已联系 / 审批通过 / 交车勾项 / 成本卡看最高可收价  

产品说明见 [`docs/产品原型.md`](docs/产品原型.md)。

## 测试

```bash
flutter test test/agent_walkthrough_test.dart
```
