# 等会儿去哪 - 阶段三 Claude Code 实现任务单

## 任务定位

| 项目 | 内容 |
| --- | --- |
| 阶段 | 阶段三 |
| 任务名称 | 天气首页、多天气状态呈现与活动选择 CTA |
| 执行者 | Claude Code 实现子 Agent |
| 任务性质 | 只进行代码编写、聚焦测试和运行验证 |
| 目标工程 | `D:/code/WhereGoing/Application` |
| 平台目标 | HarmonyOS 6.1.0 / API 23 元服务，Stage 模型 |
| 前置门槛 | 用户已确认阶段二天气数据与多天气决策测试通过 |

阶段三的目标是把阶段二通过的 `WeatherDecision` 最小文本结果，升级为真正可验收的天气灵感首页。它只做首页体验，不做附近地点查询、地图、桌面卡片或路线能力。

## 子 Agent 强制指令

1. 你只负责本阶段代码实现、必要测试和验证回报，不重新撰写产品需求，不调用其他 Agent。
2. 开始编码前，必须读取本任务单和指定输入文件，并先报告预计创建/修改的精确文件范围。
3. 必须使用 `harmony-next` skill 约束 ArkUI / ArkTS / 状态管理用法，尤其当前页面已使用 `@ComponentV2`、`@Local`、`@ObservedV2`、`@Trace`。
4. 延续现有 MVVM：阶段二 `WeatherDecision` 仍是首页输入；页面/组件只负责展示、活动选择和 CTA 文案，不重新实现天气规则。
5. 不得暗中接入 Map Kit、地点搜索、路线、卡片、精确定位、后台定位或新的 Weather 规则。

## 必须读取的输入

### 产品与阶段任务

1. `D:/code/WhereGoing/docs/product/2026-05-26-product-baseline.md`
2. `D:/code/WhereGoing/docs/product/2026-05-26-page-state-and-mvp-plan.md`
3. `D:/code/WhereGoing/docs/product/2026-05-26-stage-2-weather-decision-implementation-task.md`

### 当前阶段二代码

1. `D:/code/WhereGoing/Application/entry/src/main/ets/model/WeatherState.ets`
2. `D:/code/WhereGoing/Application/entry/src/main/ets/domain/WeatherDecisionEngine.ets`
3. `D:/code/WhereGoing/Application/entry/src/main/ets/viewmodel/WeatherViewModel.ets`
4. `D:/code/WhereGoing/Application/entry/src/main/ets/viewmodel/LocationViewModel.ets`
5. `D:/code/WhereGoing/Application/entry/src/main/ets/pages/Index.ets`
6. `D:/code/WhereGoing/Application/entry/src/test/WeatherDecisionEngine.test.ets`
7. `D:/code/WhereGoing/Application/entry/src/test/WeatherState.test.ets`

### 视觉参考

1. `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/_1/screen.png`
2. `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/_2/screen.png`
3. `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/misty_rain_weather/DESIGN.md`
4. `D:/code/WhereGoing/stitch_wait_go_service/stitch_wait_go_service/radiant_horizon/DESIGN.md`

视觉参考只作为方向，不能直接照搬其中与产品基线冲突的内容。

## 阶段二交接合同

阶段三必须消费已有 `WeatherDecision` 输出，不绕过或重写决策引擎。

| 输入 | 当前来源 | 阶段三用途 |
| --- | --- | --- |
| `decisionType` | `WeatherDecision.decisionType` | 决定首页视觉状态与安全边界 |
| `headline` | `WeatherDecision.headline` | 出发窗口卡主标题 |
| `evidence` | `WeatherDecision.evidence` | 出发窗口卡依据说明 |
| `timePrecision` | `WeatherDecision.timePrecision` | 决定是否展示分钟级/小时级/当前状态/安全限制样式 |
| `recommendedActivities` | `WeatherDecision.recommendedActivities` | 三个活动菜单 |
| `restrictOutdoor` | `WeatherDecision.restrictOutdoor` | 户外活动弱化、安全提示样式 |
| `activeAlert` | `WeatherDecision.activeAlert` | 预警覆盖状态 |
| `updatedAt` | `WeatherDecision.updatedAt` | 数据更新时间 |
| `cityName` | `WeatherDecision.cityName` | 顶部位置展示，可缺失 |

当前 `DecisionType` 已包含：

- `ALERT`
- `DUST`
- `FOG`
- `HAZE`
- `SNOW_OR_ICE`
- `RAIN`
- `HOT_COLD_WINDY`
- `SUNLIGHT`
- `CLOUDY_OVERCAST`
- `DATA_LIMITED`

## 本阶段目标

阶段三完成后，用户应能在定位和天气成功后看到一个完整首页，而不是阶段二的最小文本列表：

1. 首页首屏突出“出发窗口”或可信限制结论。
2. 雨、晴/日照、阴/多云、雾、霾、预警具备可区分的视觉状态。
3. 雪/结冰、沙尘、冷热/大风、数据不足具备通用安全或降级呈现。
4. 首页固定展示三个活动选项，活动来源于 `WeatherDecision.recommendedActivities`。
5. 用户选择活动后，主按钮文案变为具体动作，例如 `查看附近书店`、`查看附近咖啡馆`。
6. 本阶段不跳转地点列表；点击具体 CTA 时只保留可交给阶段四的选择状态，或展示“附近地点下一阶段接入”的轻提示，不调用 Map。
7. 定位失败、天气失败、Weather capability blocked 等阶段一/二状态不回归。

## 不在本阶段实现

| 不实现内容 | 后续阶段 |
| --- | --- |
| 附近地点查询、地点列表、地点详情 | 阶段四 |
| Map Kit、地图组件、外部地图跳转 | 阶段四或增强阶段 |
| 地点距离、步行时间、路线、导航 | 阶段四以后，且需专项验证 |
| 桌面元服务卡片 | 阶段五 |
| LiveForm、Live View、卡片内交互 | 非 MVP |
| 新增天气请求字段或改写天气规则 | 非本阶段 |
| 新增定位权限、精确位置、持续/后台定位 | 不允许 |

## 首页信息架构

阶段三首页成功态必须采用以下结构：

| 层级 | 模块 | 数据来源 | 要求 |
| --- | --- | --- | --- |
| 1 | 顶部区域 | `cityName`、当前状态样式 | 可缺失城市名；不阻塞首页 |
| 2 | 出发窗口卡 | `headline`、`evidence`、`timePrecision`、`activeAlert` | 首屏最高优先级 |
| 3 | 依据/时间线区域 | `timePrecision`、`decisionType`、`updatedAt` | 可使用简化时间线或标签，不得伪造不存在的数据 |
| 4 | 活动菜单 | `recommendedActivities` | 正好三个活动选项 |
| 5 | 主 CTA | 选中活动状态 | 未选中时提示选择；选中后为具体地点动作 |
| 6 | 数据说明 | `updatedAt`、必要归因/服务状态 | 不压过出发窗口 |

### 主 CTA 合同

| 用户状态 | 主按钮文案 | 行为 |
| --- | --- | --- |
| 未选择活动 | `先选一个想做的事` 或等价禁用提示 | 不进入地点流程 |
| 选择 `BOOKSTORE` | `查看附近书店` | 本阶段不查地点；保留选择状态或提示下一阶段接入 |
| 选择 `CAFE` | `查看附近咖啡馆` | 同上 |
| 选择 `CINEMA` | `查看附近电影院` | 同上 |
| 选择 `MUSEUM` | `查看附近博物馆` 或 `查看附近美术馆/博物馆` | 同上 |
| 选择 `PARK` | `查看附近公园` | 风险天气下若该活动仍被输出，也必须遵循 `restrictOutdoor` 弱化提示 |
| 选择 `ATTRACTION` | `查看附近景点` | 同上 |
| 选择 `SHOPPING_CENTER` | `查看附近商场` | 同上 |
| 选择 `LIBRARY` | `查看附近图书馆` | 同上 |

禁止继续使用阶段二或 Stitch 中的泛化文案 `看看附近去哪`。

## 多天气视觉状态要求

### 首批重点状态

| `decisionType` | 首页主题方向 | 必须表达 | 活动呈现要求 |
| --- | --- | --- | --- |
| `RAIN` | 雨天蓝灰、湿润、柔和 | 降雨时间/限制结论，分钟或小时精度由 `timePrecision` 控制 | 室内活动优先 |
| `SUNLIGHT` | 暖黄色、轻盈、户外感 | 日落前窗口或晴朗当前状态，不能只写“适宜出行” | 户外活动可正常突出 |
| `CLOUDY_OVERCAST` | 中性色、安静稳定 | 未来短时稳定或当前稳定 | 室内外均衡 |
| `FOG` | 低对比、雾感、克制 | 能见度/近距离室内优先 | 弱化远距离户外 |
| `HAZE` | 灰黄、空气限制感 | 空气不佳，减少户外久留；无 AQI 不显示数值 | 室内活动突出 |
| `ALERT` | 高优先级警示样式 | 预警标题/类型，安全提示覆盖普通灵感 | 安全/室内活动突出 |

### 通用安全状态

| `decisionType` | 呈现方式 |
| --- | --- |
| `DUST` | 使用安全限制卡样式，突出减少户外暴露 |
| `SNOW_OR_ICE` | 使用湿滑/谨慎出行样式，推荐附近室内 |
| `HOT_COLD_WINDY` | 使用体感限制样式，突出室内或短距离 |
| `DATA_LIMITED` | 使用可信降级样式，提示天气信息不足和重试 |

通用安全状态可以先复用一套 `SafetyHomeState` 组件，不要求单独高保真插画，但不能空白或回退成晴天/雨天错误状态。

## Stitch 素材修订要求

| 参考素材 | 可保留 | 必须修订 |
| --- | --- | --- |
| `_1` 雨天首页 | 出发窗口优先、雨势时间轴、三个室内活动方向 | 活动选择后 CTA 必须具体化，例如 `查看附近书店` |
| `_2` 晴天首页 | 暖黄色主题、轻户外氛围 | 不得只写“阳光正好，适宜出行”；必须显示日落/日照时间价值或当前晴朗可信表达 |
| `_3` 附近书店页 | 仅作为后续阶段参考 | 本阶段不实现地点列表、步行时间或地图入口 |
| `_4` 卡片概念 | 不进入本阶段 | 本阶段不做桌面卡片 |
| `_5` 互动概念 | 不进入本阶段 | 不做互动卡片 |

## 允许修改的文件范围

执行 Agent 可按工程实际拆分组件，但开始前必须列出精确路径。

| 路径范围 | 允许职责 |
| --- | --- |
| `Application/entry/src/main/ets/pages/Index.ets` | 将阶段二最小成功态替换为首页组件接入；保留定位/天气错误状态 |
| `Application/entry/src/main/ets/components/` | 新建首页、出发窗口卡、活动菜单、天气状态组件 |
| `Application/entry/src/main/ets/model/` | 新增首页 UI 状态、活动选择、CTA 文案映射等纯展示合同 |
| `Application/entry/src/main/ets/viewmodel/` | 新增或调整首页 UI ViewModel，只处理选择状态和页面级展示状态 |
| `Application/entry/src/main/resources/base/element/` 及 light/dark 对应资源 | 新增本阶段需要的颜色、字符串、尺寸资源 |
| `Application/entry/src/test/` 或 `src/ohosTest/` | 增加活动选择、CTA 文案、状态映射、组件/ViewModel 状态测试 |

### 只读或谨慎修改

| 路径 | 规则 |
| --- | --- |
| `WeatherState.ets` | 除非阶段三 UI 状态必须补充展示字段，否则不得破坏阶段二合同 |
| `WeatherDecisionEngine.ets` | 不允许为了 UI 方便改写决策规则 |
| `WeatherService.ets`、`QWeatherMapper.ets` | 不属于本阶段 |
| `LocationViewModel.ets`、`WeatherViewModel.ets` | 只允许为页面状态接入做最小非破坏调整 |

## 禁止事项

| 禁止事项 | 检查方式 |
| --- | --- |
| 导入或调用 Map Kit / site / navi / petalMaps | 搜索 Kit 导入和关键词 |
| 创建附近地点页或地点列表 | 搜索页面路由和地点模型 |
| 显示步行时间、路线、营业状态 | 搜索文案与字段 |
| 导入或配置 Form / LiveForm / Live View | 搜索扩展能力与卡片配置 |
| 新增 `ohos.permission.LOCATION` 或其他敏感权限 | 检查 `module.json5` |
| 在 UI 内重新计算天气规则 | 检查页面/组件是否直接判断 Weather 原始字段或 condition code |
| 使用无法稳定检索的活动类别文案 | 检查活动选项是否来自阶段二稳定类别 |
| 只实现雨天和晴天，漏掉雾、霾、阴天、预警 | 检查状态映射测试 |

## 编码任务拆解

### H1：建立首页展示模型与 CTA 映射

实现内容：

1. 定义首页展示状态，将 `WeatherDecision` 映射为主题、状态标签、提示文案、活动选择状态和 CTA 文案。
2. 为 `ActivityCategory` 建立具体 CTA 文案映射。
3. 为 `DecisionType` 建立主题/状态样式映射，至少覆盖全部十种决策类型。

验收：

- 未选活动时 CTA 不可进入地点流程。
- 选择任意活动后 CTA 具体化。
- 每个 `DecisionType` 都有映射，不存在默认空白。

### H2：拆分首页组件并替换阶段二最小成功态

实现内容：

1. 将 `Index.ets` 中阶段二的 `weatherSuccessContent()` 最小文本结果，替换为首页组件或清晰的 Builder 结构。
2. 首页组件至少包含顶部、出发窗口卡、依据区域、活动菜单、主 CTA、更新时间/数据说明。
3. 保留定位引导、定位失败、天气加载、天气失败、capability blocked 状态。

验收：

- 定位/天气状态链路不回归。
- 成功态首屏突出 `headline`。
- 页面不直接导入 Weather Kit 或 Map Kit。

### H3：实现多天气状态视觉

实现内容：

1. 为 `RAIN`、`SUNLIGHT`、`CLOUDY_OVERCAST`、`FOG`、`HAZE`、`ALERT` 实现可区分视觉状态。
2. 为 `DUST`、`SNOW_OR_ICE`、`HOT_COLD_WINDY`、`DATA_LIMITED` 实现通用安全/降级状态。
3. 根据 `timePrecision` 控制分钟级、小时级、当前状态、安全限制的依据展示。

验收：

- 晴天状态不得只显示“适宜出行”。
- 雨天状态不得在无分钟精度时伪装成分钟级时间线。
- 雾/霾/预警状态不会显示高风险户外鼓励样式。

### H4：实现活动菜单选择与主 CTA

实现内容：

1. 活动菜单显示 `recommendedActivities` 的三个选项。
2. 用户点击活动后，选中态清晰可见。
3. 主 CTA 根据选中活动切换为具体动作。
4. 点击主 CTA 不进入地点列表；可保留选择状态，或使用轻提示说明“附近地点下一阶段接入”。

验收：

- 选择 `BOOKSTORE` 后按钮为 `查看附近书店`。
- 不再出现泛化 `看看附近去哪`。
- 没有 Map、地点页或路线逻辑。

### H5：补充测试与回归验证

实现内容：

1. 对 `DecisionType` 到首页主题/状态映射做测试。
2. 对活动选择和 CTA 文案做测试。
3. 对风险状态弱化户外或安全样式的映射做测试。
4. 运行阶段一/二相关已有测试，确认定位和天气决策不回归。
5. 运行 `entry` 构建，并在可用设备/模拟器上查看关键状态页面。

验收：

- 构建通过。
- 新增测试通过。
- 已有阶段一/二测试通过或明确说明不可运行原因。
- 至少提供雨、晴/日照、阴、雾、霾、预警六类状态的截图/观察说明；无法真实构造时用可控 mock/测试入口或说明限制。

## 验收标准

| 编号 | 验收项 | 通过条件 |
| --- | --- | --- |
| S3-01 | 首页差异点 | 成功态首屏突出出发窗口或安全限制结论 |
| S3-02 | 多天气覆盖 | 雨、晴/日照、阴/多云、雾、霾、预警有可区分状态 |
| S3-03 | 通用安全状态 | 沙尘、雪/结冰、冷热/大风、数据不足不空白、不误用晴雨状态 |
| S3-04 | 可信表达 | UI 不超过 `timePrecision` 和阶段二决策输出精度 |
| S3-05 | 三活动菜单 | 首页稳定展示三个活动选项 |
| S3-06 | 选择态 | 选中活动有明确视觉反馈 |
| S3-07 | CTA 具体化 | 选择后按钮文案为 `查看附近X`，不再使用泛化 CTA |
| S3-08 | 范围控制 | 未接入地点、Map、路线、卡片、精确/持续定位 |
| S3-09 | 架构边界 | 页面/组件不重新计算天气规则，不直接调用 Weather Kit |
| S3-10 | 回归验证 | 阶段一定位、阶段二天气加载/失败/决策链路不回归 |

## 阶段三通过门槛

进入阶段四前，至少需要：

1. `entry` 构建成功。
2. 首页状态映射、活动选择、CTA 文案测试通过。
3. 阶段一定位和阶段二天气决策相关测试未回归。
4. 首页能以阶段二真实或可控决策结果展示六类重点状态。
5. 子 Agent 明确回报：本阶段没有引入地点、Map、路线、卡片或新权限。

## 需要回报给主 Agent / 用户的结果

实现 Agent 完成后仅在对话中回报，不创建新的产品/设计文档。回报必须包含：

1. 创建或修改的文件列表及职责。
2. 首页组件结构和状态映射说明。
3. 活动选择与 CTA 文案映射说明。
4. 已覆盖的天气状态、通用安全状态和截图/观察证据。
5. 构建、测试、设备/模拟器验证结果。
6. 阶段一/二是否回归验证。
7. 未关闭问题、视觉不足和阶段四需要消费的活动选择合同。

## 可直接交给 Claude Code 实现 Agent 的提示词

```text
你是「等会儿去哪」HarmonyOS 6 元服务的阶段三实现 Agent，只负责代码实现、必要测试和验证，不负责重新设计需求，也不要调用其他 Agent。

严格按照以下任务单执行：
D:/code/WhereGoing/docs/product/2026-05-28-stage-3-home-weather-ui-implementation-task.md

开始前必须：
1. 读取任务单列出的产品基线、页面状态文档、阶段二任务文档、当前 WeatherState / WeatherViewModel / WeatherDecisionEngine / Index 代码和 Stitch 视觉参考。
2. 使用 harmony-next skill 约束 ArkUI、ArkTS 和状态管理 V2 写法。
3. 先向用户列出预计创建/修改的精确文件路径与职责，再开始写代码。

实现范围：
1. 消费阶段二 WeatherDecision，构建真正的天气首页成功态。
2. 实现出发窗口卡、依据/时间线区域、三个活动菜单、活动选中态和主 CTA 文案。
3. 覆盖 RAIN、SUNLIGHT、CLOUDY_OVERCAST、FOG、HAZE、ALERT 六类重点视觉状态。
4. 覆盖 DUST、SNOW_OR_ICE、HOT_COLD_WINDY、DATA_LIMITED 的通用安全/降级状态。
5. 选择活动后 CTA 必须具体化，例如 BOOKSTORE → 查看附近书店；不再出现“看看附近去哪”。
6. 保留阶段一定位和阶段二天气加载/失败/capability blocked 流程。

严格禁止：
1. 不接入 Map Kit、地点搜索、地点页、地图、距离、步行时间、路线或导航。
2. 不接入 Form/LiveForm/Live View 或桌面卡片。
3. 不新增 ohos.permission.LOCATION 或任何新敏感权限。
4. 不在 UI 中重新计算天气规则，不直接调用 Weather Kit。
5. 不只实现雨天和晴天，必须覆盖阴天、雾、霾、预警。
6. 不使用无法稳定检索的活动类别文案。

完成要求：
1. 实际运行 entry 构建和新增测试。
2. 回归阶段一定位与阶段二天气决策相关测试。
3. 给出雨、晴/日照、阴/多云、雾、霾、预警六类状态的验证说明或截图证据。
4. 回报改动文件、组件结构、状态映射、活动 CTA 映射、验证结果和阶段四需要消费的选择合同。
```
