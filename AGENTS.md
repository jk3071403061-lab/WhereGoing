# AGENTS.md

本文件是「等会儿去哪」项目中所有 Codex / Claude Code / 其他代码 Agent 的工作约束。任何 Agent 在读取具体任务单前，必须先读取本文件。

## 项目定位

「等会儿去哪」是一个 HarmonyOS 6 元服务，面向独自出行用户临时决定接下来 1-2 小时去哪。

产品核心不是传统天气预报，而是：

1. 基于当前位置未来 1-2 小时天气变化，给出“出发窗口”或可信限制结论。
2. 首页提供 3 个适合当前天气的活动建议。
3. 用户选择活动后，再进入附近具体地点推荐。

首版 MVP 必须保持低决策成本：少量明确选项、清晰主动作、完整失败兜底。

## 必读文档

开始任何任务前，至少读取：

- `D:/code/WhereGoing/docs/product/2026-05-26-product-baseline.md`
- `D:/code/WhereGoing/docs/product/2026-05-26-technical-feasibility.md`
- `D:/code/WhereGoing/docs/product/2026-05-26-page-state-and-mvp-plan.md`

按阶段读取对应任务单：

- 阶段一定位：`D:/code/WhereGoing/docs/product/2026-05-26-stage-1-entry-location-implementation-task.md`
- 阶段一天返修：`D:/code/WhereGoing/docs/product/2026-05-26-stage-1-remediation-implementation-task.md`
- 阶段二天气：`D:/code/WhereGoing/docs/product/2026-05-26-stage-2-weather-decision-implementation-task.md`
- 阶段二日落窗口返修：`D:/code/WhereGoing/docs/product/2026-05-28-stage-2-sunset-window-remediation-task.md`
- 阶段三首页 UI：`D:/code/WhereGoing/docs/product/2026-05-28-stage-3-home-weather-ui-implementation-task.md`

若任务单与本文件冲突，以更严格的约束为准。

## 工程事实

正式业务工程位于：

- `D:/code/WhereGoing/Application`

关键事实：

- 应用类型：`atomicService`
- 目标 SDK：HarmonyOS `6.1.0(23)`
- 主模块：`Application/entry`
- Stage 入口：`Application/entry/src/main/ets/entryability/EntryAbility.ets`
- 页面入口：`Application/entry/src/main/ets/pages/Index.ets`
- 页面注册：`Application/entry/src/main/resources/base/profile/main_pages.json`
- 当前用户权限策略：保留 `ohos.permission.INTERNET` 和阶段一已确认的 `ohos.permission.APPROXIMATELY_LOCATION`

不要把 `CloudProgram` 或 `cloud_objects` 当作当前 MVP 的核心业务依赖；除非任务明确要求，不要删除或重构它们。

## 分支与工作树规则

1. 每个阶段或大功能应在独立分支上工作。
2. 当前 UI 优化相关分支为 `feature/main-page-ui-optimization`。
3. 开始写代码前必须执行并汇报：
   - `git status --short --branch`
4. 仓库可能存在其他 Agent 或用户留下的未提交改动。不要回滚、格式化、覆盖或移动与你任务无关的文件。
5. 如果需要修改一个已有脏文件，先确认该文件是否属于当前任务；只改必要区域。
6. 禁止使用破坏性命令，例如 `git reset --hard`、`git checkout -- .`、`git clean -fd`，除非用户明确要求。
7. 不要提交、push 或开 PR，除非用户明确要求。

## HarmonyOS API 规则

所有 HarmonyOS 能力必须基于官方文档或本项目目标 API 版本验证，不允许凭印象实现。

可使用本地 `harmony-next` skill 查官方离线参考。常用官方参考路径：

- Weather Service Kit：`C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/weatherService（天气数据服务）.md`
- Location Kit：`C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/modules/ohos/@ohos.geoLocationManager (位置服务).md`
- Map 地点搜索：`C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/site（地点搜索）.md`
- Map 组件：`C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/components/MapComponent（地图组件）.md`
- Map 路径规划：`C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/navi（路径规划）.md`
- Form 卡片：`C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/modules/ohos/@ohos.app.form.FormExtensionAbility (FormExtensionAbility).md`
- LiveForm：`C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/modules/ohos/@ohos.app.form.LiveFormExtensionAbility  (LiveFormExtensionAbility).md`
- ArkUI 状态管理 V2：`C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/guides/@ObservedV2与@Trace：类属性变化观测.md`

实现前必须确认：

- API 是否支持元服务。
- API 是否支持目标 API 23。
- 是否需要用户权限。
- 是否需要开发者侧服务开通、鉴权、配额或真机验证。
- 字段是否可选，缺失时如何降级。

## 产品与能力边界

### 必须保持

- 首页首屏突出“出发窗口”。
- 天气不仅覆盖雨天和晴天，还必须覆盖阴/多云、雾、霾、预警，以及雪/结冰、沙尘、冷热/大风等通用安全状态。
- 推荐活动必须能映射到稳定地点类别，例如书店、咖啡馆、电影院、博物馆/美术馆、公园、景点、商场、图书馆。
- 用户选择活动后，主 CTA 必须具体化，例如 `查看附近书店`。
- 定位、天气、地点、卡片各自有失败兜底，不展示假数据。

### 禁止越界

除非任务单明确进入对应阶段，否则不得实现：

- Map Kit 地点搜索、地点详情、地图页面。
- 路线规划、步行时间、导航、营业实时性。
- `FormExtensionAbility` 桌面卡片。
- `LiveFormExtensionAbility`、Live View、卡片内地图交互。
- 精确位置权限 `ohos.permission.LOCATION`。
- 持续定位、后台定位、地理围栏。
- 用户账号、社交、收藏、个性化画像。

MVP 地点列表在 Map 阶段前不得显示步行耗时。可以显示直线距离，前提是地点能力已验证。

## 架构规则

当前工程应保持 MVVM 和职责隔离：

- `model/`：状态、合同、枚举、纯数据结构。
- `service/`：Kit 调用、网络/SDK 适配、底层错误分类。
- `domain/`：纯业务规则，例如天气决策引擎。
- `viewmodel/`：页面状态、用户动作、服务调用协调。
- `components/`：ArkUI 展示组件。
- `pages/`：页面装配、导航入口、状态承载。

页面和组件不得直接：

- 调用 Weather Service Kit。
- 调用 Location Kit。
- 调用 Map Kit。
- 根据原始天气 code 重算天气规则。
- 写入业务服务错误分类。

UI 只能消费已经由 ViewModel / domain 层整理好的状态合同，例如 `WeatherDecision`。

## 天气表达规则

不得输出超过数据精度的结论：

- 没有 `minute` 分钟降水数据，不得写精确分钟雨停/变小。
- 没有 `hourly`，不得写未来 1-2 小时趋势。
- 没有 `daily.sun.sunset`，不得写日落前剩余时间。
- 没有 AQI，不得显示 AQI 数值或污染等级。
- 有预警时，预警优先覆盖普通灵感推荐。

晴天首页不能只写“适宜出行”。必须体现时间价值，例如日落前窗口、阳光变柔和、或当前窗口限制。

## UI 与资源规则

Stitch 参考图位于：

- `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/_1`
- `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/_2`
- `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/_3`
- `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/_4`
- `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/_5`

参考图只作为方向，不能直接照搬存在产品冲突的内容。

当前 UI 优化重点：

- `_2` 是晴天视觉参考，不是当前真实前端页面。
- UI 不能只优化晴天，必须保留全天气状态映射。
- 不允许使用远程图片 URL。
- 天气装饰图片应先放在 `design-assets/weather-illustrations/`，再按 HarmonyOS 资源规范复制到 `Application/entry/src/main/resources/base/media/`。
- 图片资源命名要稳定，例如 `weather_sunny_soft_sun.png`。
- 太阳、雨云、雾、霾、预警等图片应是装饰，不得遮挡标题、时间轴、活动卡片或 CTA。

活动文案禁止使用无法稳定检索的类别，例如“小展”“露天美术馆”“雨声角落”“城市秘密基地”。如果参考图包含这些内容，必须替换。

## 构建与验证

从 `D:/code/WhereGoing/Application` 执行 entry 构建：

```powershell
node 'D:\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js' assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug --no-daemon --info
```

如果本机 DevEco / SDK / hdc 环境不可用，必须明确报告环境阻塞，不能声称通过。

检查设备：

```powershell
D:\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe list targets
```

测试要求：

- 优先运行与当前阶段相关的已有测试。
- 新增功能应补充聚焦测试，例如状态映射、CTA 文案、错误分类、纯规则输出。
- 如果测试命令或设备环境不可用，报告未验证项和原因。
- 未经构建或运行验证，不得使用 `PASS`、`已完成`、`可进入下一阶段` 等结论。

## 实现前检查清单

任何实现 Agent 写代码前必须回复：

1. 当前分支。
2. `git status --short --branch` 摘要。
3. 已读取的任务单和关键文件。
4. 预计创建或修改的精确文件路径。
5. 每个文件的职责。
6. 本任务明确不触碰的范围。

## 完成回报格式

任务完成后按以下格式回报：

```markdown
# 阶段/任务结果

## 1. 修改文件
| 文件 | 职责 | 说明 |
| --- | --- | --- |

## 2. 实现内容
- 

## 3. 范围边界
- 未引入 Map / 路线 / 卡片 / 新权限：
- 是否保持 MVVM：
- 是否保留阶段前置流程：

## 4. 验证结果
| 命令或场景 | 结果 | 关键输出/阻塞原因 |
| --- | --- | --- |

## 5. 剩余风险
- 

## 6. 交给下一阶段的合同
- 
```

## 安全与敏感信息

- 不要修改、复制、打印或外传签名证书、profile、keystore、密码等敏感配置。
- 不要把本地绝对路径中的密钥材料写入文档或日志。
- 不要新增网络服务、远程资源依赖或第三方 SDK，除非任务单明确要求并经过用户确认。

## 当前阶段备注

截至 2026-05-31，主线工作集中在 `feature/main-page-ui-optimization` 分支的主页面 UI 优化：

- 参考 `_2` 晴天预览图的配色、卡片和时间轴方向。
- 同时优化全部天气状态，不只做晴天。
- 天气插画资源应使用本地 PNG，不使用远程 URL。
- 阶段三仍禁止地点、Map、路线、卡片和新权限。
