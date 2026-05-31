# 等会儿去哪 - 阶段四 Claude Code 实现任务单

## 任务定位

| 项目 | 内容 |
| --- | --- |
| 阶段 | 阶段四 |
| 任务名称 | 选中活动后的附近地点推荐与步行路线闭环 |
| 执行者 | Claude Code 实现子 Agent |
| 任务性质 | 只进行代码编写、必要测试和运行验证 |
| 目标工程 | `D:/code/WhereGoing/Application` |
| 平台目标 | HarmonyOS 6.1.0 / API 23 元服务，Stage 模型 |
| 建议分支 | `feature/stage-4-nearby-places-routing` |
| 前置门槛 | 阶段三首页 UI、多天气状态、活动选择 CTA 已通过验收 |

阶段四的目标是打通“选中活动 -> 查看附近具体地点 -> 看懂步行成本”的 MVP 闭环。用户在首页选择一个稳定活动类别，例如 `躲进书店`，点击具体 CTA `查看附近书店` 后，应进入普通元服务页面中的附近地点列表，并看到可验证的步行时间、路线距离和路线折线预览。

本阶段可以接入 Map Kit `navi.getWalkingRoutes` 做步行路线专项验证和实现；仍不做正式导航、驾车/骑行/公交路线、桌面卡片或互动卡片。

## Goal

在不破坏阶段一定位、阶段二天气决策、阶段三首页 UI 的前提下，实现一个可构建、可测试、可验收的附近地点推荐流程：

1. 消费阶段三已有 `StageFourSelectionContract`。
2. 使用阶段一已有当前位置作为地点搜索输入。
3. 使用 Map Kit `site.nearbySearch` 按稳定 POI 类型查询附近地点。
4. 使用 Map Kit `navi.getWalkingRoutes` 为可展示地点计算步行路线。
5. 在普通元服务页面展示地点名称、地址或区域、步行时间、路线距离和路线折线预览。
6. 覆盖加载、无结果、地点服务错误、路线服务错误、Map 服务未开通/鉴权失败等状态。
7. 保证不出现正式导航、驾车/骑行/公交路线、营业实时性等未纳入本阶段的能力。

## 子 Agent 强制指令

1. 开始编码前，必须先读取 `D:/code/WhereGoing/AGENTS.md` 和本任务单。
2. 开始编码前，必须执行并回报 `git status --short --branch`。
3. 如果当前工作树有其他 Agent 或用户留下的改动，不得回滚、格式化、覆盖或移动无关文件。
4. 若要新开分支，先确认当前工作树不会因切分支丢失未提交改动；不能使用 `git reset --hard`、`git clean -fd`、`git checkout -- .`。
5. 必须使用本地 `harmony-next` 官方离线参考核验 Map Kit `site`、`navi`、`MapComponent`、`MapPolyline` API，不允许凭印象补全参数、错误码、返回字段或 POI 类型。
6. 保持 MVVM 职责隔离：页面/组件只展示状态，不直接调用 Map Kit。
7. 不得新增精确定位权限 `ohos.permission.LOCATION`，不得改成持续定位、后台定位或地理围栏。
8. 只允许接入 `navi.getWalkingRoutes` 作为步行路线能力；不得接入驾车、骑行、公交、中转、正式导航或路线导航按钮。
9. 不得接入桌面卡片、LiveForm、Live View 或卡片内地图交互；路线折线只能在普通元服务页面内展示。
10. 完成后必须给出构建、测试、真机/模拟器或环境阻塞证据。

## 必须读取的输入

### 全局与产品文档

1. `D:/code/WhereGoing/AGENTS.md`
2. `D:/code/WhereGoing/docs/product/2026-05-26-product-baseline.md`
3. `D:/code/WhereGoing/docs/product/2026-05-26-technical-feasibility.md`
4. `D:/code/WhereGoing/docs/product/2026-05-26-page-state-and-mvp-plan.md`
5. `D:/code/WhereGoing/docs/product/2026-05-28-stage-3-home-weather-ui-implementation-task.md`

### 当前代码合同

1. `D:/code/WhereGoing/Application/entry/src/main/ets/model/LocationState.ets`
2. `D:/code/WhereGoing/Application/entry/src/main/ets/viewmodel/LocationViewModel.ets`
3. `D:/code/WhereGoing/Application/entry/src/main/ets/model/WeatherState.ets`
4. `D:/code/WhereGoing/Application/entry/src/main/ets/model/HomeWeatherState.ets`
5. `D:/code/WhereGoing/Application/entry/src/main/ets/viewmodel/HomeWeatherViewModel.ets`
6. `D:/code/WhereGoing/Application/entry/src/main/ets/pages/Index.ets`
7. `D:/code/WhereGoing/Application/entry/src/main/ets/components/`
8. `D:/code/WhereGoing/Application/entry/src/main/resources/base/profile/main_pages.json`
9. `D:/code/WhereGoing/Application/entry/src/main/module.json5`

### 官方离线参考

1. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/site（地点搜索）.md`
2. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/POI类型值.md`
3. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/components/MapComponent（地图组件）.md`
4. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/MapComponentController.md`
5. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/MapPolyline.md`
6. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/mapCommon（地图属性模型）.md`
7. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/petalMaps（拉起地图应用）.md`
8. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/navi（路径规划）.md`

`navi.getWalkingRoutes`、`MapComponent`、`MapComponentController.addPolyline` 是本阶段新增验证与实现范围；`petalMaps` 仍只作为外部地图可选增强。本阶段不得把外部地图跳转当作主流程。

## 当前已知代码事实

阶段三已经在 `HomeWeatherState.ets` 中定义阶段四输入合同：

```ts
export interface StageFourSelectionContract {
  category: ActivityCategory;
  activityDisplayName: string;
  ctaText: string;
  weatherDecisionType: DecisionType;
  weatherHeadline: string;
  restrictOutdoor: boolean;
  cityName: string | null;
  updatedAt: string;
  nextStageHint: string;
}
```

阶段三 `HomeWeatherViewModel` 已能根据当前选中活动生成 `selectionContract(decision)`。阶段四不得重新发明首页活动选择合同，应优先消费此合同。

阶段一位置合同包含 `latitude`、`longitude`、`accuracy`、`timestamp`。阶段四必须使用当前位置输入 Map Kit 地点搜索和步行路线起点，不得新增精确定位权限。若模糊位置导致路线不稳定，必须降级为“路线暂不可用”或仅展示地点信息，不得诱导用户认为结果是精确导航。

用户已说明 AGC 中地图权限已配置。实现 Agent 仍必须通过构建、设备或模拟器运行、真实返回或明确错误码来验证 `site` 和 `navi` 能力；不能仅凭 AGC 配置声明通过。

## 官方能力核验基线

| 能力 | 官方结论 | 阶段四使用方式 |
| --- | --- | --- |
| `site.nearbySearch` | Stage 模型；SystemCapability.Map.Core；元服务 API 从 4.1.0(11) 支持 | 必用，查询附近地点列表 |
| `NearbySearchParams.location` | 必填，类型为 `mapCommon.LatLng` | 使用阶段一当前位置，经纬度语义按 Map Kit 文档确认 |
| `NearbySearchParams.radius` | 单位米，取值 `[1, 50000]`，默认 1000 | MVP 建议 3000 米，可扩展到 5000 米；不得超范围 |
| `NearbySearchParams.poiTypes` | `Array<string>`，取值来自 `HwLocationType` | 使用稳定 POI 类型，不用难检索自然语言类别 |
| `NearbySearchParams.pageSize` | `[1, 20]`，默认 20 | MVP 建议 10 或 15 |
| `NearbySearchResult.sites` | 地点结果数组 | 归一化为页面列表模型 |
| `Site.siteId` | 地点唯一主键 | 可用于后续详情；MVP 列表必须保留 |
| `Site.name` | 可选地点名称 | 缺失时降级为“未命名地点”或过滤，需一致处理 |
| `Site.formatAddress` | 可选格式化地址 | 缺失时用地址组件可用字段拼接，仍缺失则显示“地址暂缺” |
| `Site.distance` | 直线距离，单位米；关键字搜索和周边搜索支持返回 | 用于初始排序和路线失败兜底；不得包装成步行距离 |
| `Site.location` | 地点经纬度，可选 | 调用步行路线前必须存在；缺失时该地点不计算路线 |
| `site.searchById` | Stage/元服务可用，按 `siteId` 获取地点详情 | 可选；不作为阶段四通过的硬性前提 |
| `petalMaps.openMapPoiDetail` | API 15+，Stage；设备能力可能返回 801 | 可选增强，未真机验证前不要作为主流程 |
| `navi.getWalkingRoutes(context, params)` | Stage 模型；SystemCapability.Map.Core；元服务 API 从 5.0.0(12) 支持传入 Context；目标 API 23 可用 | 必用，计算当前位置到地点的步行路线 |
| `RouteParams.origins` | `Array<RouteCoordinate>`，起点坐标列表 | 使用当前位置；MVP 只传一个起点，避免多起点复杂度 |
| `RouteParams.destination` | `RouteCoordinate`，目的地 | 使用 `Site.location` |
| `RouteParams.language` | `zh_CN` 或 `en` | MVP 使用 `zh_CN` |
| `RouteResult.routes` | `Array<Route>`；无结果返回空数组 | 取首条路线作为 MVP 展示 |
| `Route.overviewPolyline` | `Array<mapCommon.LatLng>`，路线折线经纬度，可选 | 优先作为地图路线折线；缺失时从 `RouteRoad.polyline` 合并 |
| `RouteStep.distance` / `duration` | 行驶/步行/骑行距离和时长，可选 | 可作为聚合来源；缺失时回退到 `RouteRoad` 聚合 |
| `RouteRoad.distance` / `duration` | 路段距离米、时长秒 | 聚合为路线距离和步行时间 |
| `RouteRoad.polyline` | 路段坐标点数组 | `overviewPolyline` 缺失时合并为路线折线 |
| `MapComponent` | Stage/元服务 API 从 4.1.0(11) 支持 | 在普通元服务页面内做路线预览 |
| `MapComponentController.addPolyline` | 可向地图添加 `MapPolyline` 覆盖物 | 用 `navi` 返回折线绘制步行路线 |

常见错误必须分类处理：

| 错误码或状态 | 含义 | 页面处理 |
| --- | --- | --- |
| `401` | 参数错误 | 开发期错误；页面显示“地点参数异常，请稍后再试”，日志保留 |
| `1002600004` | The Map permission is not enabled | 开发者侧 Map 服务未开通/权限问题；页面显示服务暂不可用 |
| `1002600003` | App authentication failed | AGC 鉴权或签名配置问题；页面显示服务暂不可用，完成报告必须列为配置阻塞 |
| `1002600006` / `1002600007` | 调用次数或 QPS 超限 | 路线能力降级，地点列表保留，显示“路线暂不可用” |
| `1002603001` | Zero result | 无结果态；允许用户返回换活动或扩大半径后重试 |
| `1002602002` | Cross-region route planning is not supported | 单个地点路线不可用；不影响其他地点 |
| `1002602004` | 起终点直线距离超限 | 本阶段理论上不应出现；若出现，隐藏路线并保留地点 |
| `1002602005` | 起点、终点或途经点不支持导航 | 单个地点路线不可用；显示地点但不显示步行时间 |
| `1002602006` | 起终点映射到同一路点 | 可显示“就在附近”或路线暂不可用，必须测试 |
| 网络/服务/内部错误 | SDK 或服务异常 | 查询失败态，提供重试 |
| 位置缺失 | 阶段一位置不可用 | 返回定位失败或引导重新定位，不调用地点搜索和路线规划 |
| 地点坐标缺失 | `Site.location` 缺失 | 地点可展示；该地点不调用路线规划 |

## 稳定活动到 POI 类型映射

阶段四必须建立纯函数映射，并用测试覆盖。

| `ActivityCategory` | 页面显示 | 官方 POI 类型候选 | 说明 |
| --- | --- | --- | --- |
| `BOOKSTORE` | 书店 | `BOOKSTORE` | 已在官方 POI 文档确认 |
| `CAFE` | 咖啡馆 | `CAFé`、`COFFEE_TEA` | 官方文档含非 ASCII `CAFé`，编码和字面值必须在 ArkTS 中实测编译；若有兼容问题，优先 `COFFEE_TEA` 并报告 |
| `CINEMA` | 电影院 | `CINEMA` | 官方 POI 文档有 `CINEMA` 一级类型 |
| `MUSEUM` | 博物馆/美术馆 | `MUSEUM`、`ART_MUSEUM`、`GALLERY` | 可以一次传多类型；如 SDK 对多类型结果不理想，按服务层合并查询并去重 |
| `PARK` | 公园 | `PARK` | 风险天气下若首页仍输出户外活动，地点页必须保留安全提示 |
| `ATTRACTION` | 景点 | `TOURIST_ATTRACTION` | 不拆成过窄小类 |
| `SHOPPING_CENTER` | 商场 | `SHOPPING_CENTER` | 官方 POI 文档确认 |
| `LIBRARY` | 图书馆 | `LIBRARY` | 官方 POI 文档确认 |

禁止使用“小展”“露天美术馆”“城市秘密基地”“雨声角落”等无法稳定映射到官方 POI 类型的检索类别。

## 本阶段范围

### 必须实现

1. 从首页具体 CTA 进入附近地点流程。
2. 地点流程必须携带 `StageFourSelectionContract`、当前位置和选中活动类别。
3. 新建地点状态模型，至少包含 `idle/loading/success/empty/error/locationUnavailable/serviceUnavailable` 等状态。
4. 新建地点搜索服务层，封装 Map Kit `site.nearbySearch`。
5. 新建步行路线服务层，封装 Map Kit `navi.getWalkingRoutes`。
6. 新建地点 ViewModel，协调地点搜索、步行路线查询、重试、无结果和错误分类。
7. 新建附近地点页面或页面内流程，展示选中活动、天气上下文、地点列表和路线预览。
8. 列表项展示地点名称、地址或区域、步行时间、路线距离；路线不可用时展示明确降级。
9. 使用 `MapComponent` 和 `addPolyline` 在普通元服务页面展示选中地点的路线折线。
10. 提供返回首页、重新搜索、无结果换活动的路径。
11. 增加聚焦测试：POI 映射、距离/时长格式化、路线结果归一化、错误分类、ViewModel 状态流转。
12. 通过 entry 构建；如本机设备不可用，明确报告未做真机验证。

### 可选实现

| 可选项 | 前提 |
| --- | --- |
| `site.searchById` 地点详情页 | 列表已通过、详情字段和错误处理已测试 |
| `petalMaps.openMapPoiDetail` 外部地图详情入口 | API 15+、设备能力和错误 801 已真机验证；不能替代列表主流程 |
| 更多路线操作说明 | 首条路线可用、`RouteRoad.instruction` 字段已验证；不影响 MVP |

### 暂不实现

| 不实现内容 | 原因 |
| --- | --- |
| 正式导航按钮 | 容易被用户理解为系统导航能力，本阶段不做 |
| 驾车/骑行/公交/中转路线 | 超出“独自临时去哪”的低决策 MVP，本阶段只做步行 |
| 营业时间、评分、人均消费 | Map Kit 当前列表合同未作为 MVP 可靠字段确认 |
| 地点收藏、历史记录、个性化排序 | 超出临时决策 MVP |
| 桌面元服务卡片 | 后续阶段 |
| LiveForm / Live View | 非 MVP |
| 精确位置权限 | 产品当前策略为模糊定位；不得新增 |

## 建议文件范围

执行 Agent 可根据工程实际调整，但编码前必须先列出精确文件路径和职责。

### 允许新增

| 路径 | 职责 |
| --- | --- |
| `Application/entry/src/main/ets/model/PlaceState.ets` | 地点列表模型、路线摘要模型、地点页状态、错误类型、POI 映射合同 |
| `Application/entry/src/main/ets/service/PlaceSearchService.ets` | Map Kit `site.nearbySearch` 封装、结果归一化、错误分类 |
| `Application/entry/src/main/ets/service/WalkingRouteService.ets` | Map Kit `navi.getWalkingRoutes` 封装、路线距离/时长/折线归一化、错误分类 |
| `Application/entry/src/main/ets/viewmodel/PlacesViewModel.ets` | 地点查询和路线查询状态机、重试、半径策略、选择合同消费 |
| `Application/entry/src/main/ets/pages/PlacesPage.ets` | 附近地点普通页面入口；如采用页面内流程，可不新增页面但需说明 |
| `Application/entry/src/main/ets/components/places/` | 地点页头部、地点列表、地点卡、路线摘要、路线地图预览、空态、错误态 |
| `Application/entry/src/test/PlaceState.test.ets` | POI 映射、距离格式化、步行时长格式化测试 |
| `Application/entry/src/test/PlaceSearchService.test.ets` | 服务错误分类和结果归一化测试；可使用 mock，不直接打真实 Map 服务 |
| `Application/entry/src/test/WalkingRouteService.test.ets` | 路线结果归一化、折线合并、路线错误分类测试；可使用 mock |
| `Application/entry/src/test/PlacesViewModel.test.ets` | 地点与路线 ViewModel 状态流转测试 |

### 允许谨慎修改

| 路径 | 允许修改点 |
| --- | --- |
| `Application/entry/src/main/ets/pages/Index.ets` | 接入首页 CTA 到地点流程的导航或页面状态切换 |
| `Application/entry/src/main/ets/viewmodel/HomeWeatherViewModel.ets` | 只允许补齐 CTA 触发后的合同输出，不改天气和活动选择规则 |
| `Application/entry/src/main/ets/components/` 现有首页组件 | 只允许把主 CTA 点击交给阶段四入口，不重做首页 UI |
| `Application/entry/src/main/resources/base/profile/main_pages.json` | 如新增 `PlacesPage`，注册页面路径 |
| `Application/entry/src/main/module.json5` | 原则上不应改；如 Map Kit 要求元数据或服务配置，必须先给出官方依据并最小修改 |

### 禁止修改或禁止引入

| 路径或能力 | 禁止事项 |
| --- | --- |
| `WeatherDecisionEngine.ets` | 不得为了地点页重写天气规则 |
| `WeatherService.ets`、`QWeatherMapper.ets` | 不属于地点阶段 |
| `LocationService.ets` | 不得改为精确、持续、后台定位 |
| `module.json5` | 不得新增 `ohos.permission.LOCATION` |
| `navi` 非步行能力 | 不得导入或调用 `getDrivingRoutes`、`getCyclingRoutes`、`getTransitRoutes`、路线矩阵或正式导航能力 |
| `FormExtensionAbility`、`LiveFormExtensionAbility` | 不得接入 |

## 页面与状态要求

### 进入方式

| 用户状态 | 行为 |
| --- | --- |
| 未选择活动 | 首页 CTA 不进入地点流程 |
| 已选择活动 | CTA 文案为具体动作，例如 `查看附近书店`，点击后进入附近地点页 |
| 位置缺失 | 不调用 Map Kit 地点和路线能力，展示定位不可用态或回到定位流程 |
| 天气数据刷新中 | 不阻塞已生成的选择合同；若合同已失效，回首页重新选择 |

### 附近地点页信息架构

| 模块 | 内容 |
| --- | --- |
| 顶部 | 返回、活动名、城市或附近范围 |
| 天气上下文 | 使用 `weatherHeadline`，例如“雨会在 16:10 后变小” |
| 安全提示 | 当 `restrictOutdoor` 为 true 时提示“优先选择近处和室内地点” |
| 查询状态 | 地点加载、路线加载、成功、无结果、失败、服务不可用 |
| 地点列表 | 名称、地址或区域、步行时间、路线距离、地点类型标签 |
| 路线预览 | 选中地点后展示普通元服务页面内地图预览和步行路线折线 |
| 底部动作 | 重试、返回换活动；不要放正式导航 |

### 地点卡字段

| 字段 | 要求 |
| --- | --- |
| 名称 | 优先 `Site.name`；缺失时有一致降级策略 |
| 地址 | 优先 `Site.formatAddress`；缺失时使用地址组件；仍缺失则“地址暂缺” |
| 距离 | 优先展示 `navi` 路线距离；路线不可用时才显示 `直线距离 xxx m/km`，并明确是直线距离 |
| 步行时间 | 使用 `navi` 路线时长；不得自行用直线距离估算时间 |
| 路线折线 | 使用 `Route.overviewPolyline`，缺失时合并 `RouteRoad.polyline`；折线缺失时不显示地图路线 |
| 类型 | 使用活动类别显示名或 `Site.poi` 中可用类型；不可展示不稳定类别 |
| 详情入口 | 可选；未验证详情时不要显示“开始导航” |

### 空态和错误态

| 状态 | 页面文案方向 | 必须动作 |
| --- | --- | --- |
| 无结果 | “附近暂时没找到合适的书店” | 返回换活动、扩大范围重试 |
| Map 服务未开通 | “地点服务暂不可用” | 重试；开发者日志保留错误码 |
| 参数错误 | “地点参数异常，请稍后再试” | 返回首页；测试覆盖 |
| 网络/服务失败 | “地点查询失败” | 重试 |
| 位置不可用 | “需要当前位置才能找附近地点” | 重新定位或返回定位流程 |
| 路线不可用 | “路线暂时算不出来” | 保留地点卡，显示直线距离兜底或隐藏路线信息 |
| 路线配额/QPS 受限 | “路线服务繁忙，先看看地点” | 保留地点列表，允许稍后重试 |

## 半径、排序与路线策略

MVP 推荐：

1. 默认半径 `3000` 米。
2. 无结果时允许扩大到 `5000` 米后重试。
3. 每页 `pageSize` 取 10 或 15。
4. 优先按 Map Kit 默认排序或距离排序；如果使用 `sortRule`，必须先核验官方类型。
5. 多 POI 类型查询合并时必须按 `siteId` 去重，并按直线距离从近到远排序。
6. 对首屏可见地点计算步行路线，建议最多前 10 个地点；并发数建议限制为 2，避免触发 QPS。
7. 路线结果按步行时间或路线距离排序前，必须确保这些地点都已完成路线计算；部分路线失败时保留直线距离排序。
8. 每个地点路线结果以 `siteId + origin latitude/longitude + destination latitude/longitude` 为缓存键，避免重复调用。

不得用 `Site.distance` 估算步行时间。只有 `navi.getWalkingRoutes` 返回有效 `duration` 后，才能显示“步行约 xx 分钟”。

## 编码任务拆解

### P1：建立地点领域模型和 POI 映射

实现内容：

1. 定义 `NearbyPlace`、`WalkingRouteSummary`、`PlaceSearchState`、`PlaceSearchErrorType` 等模型。
2. 定义 `ActivityCategory -> POI types` 纯函数映射。
3. 定义距离格式化函数，例如 `280 m`、`1.6 km`；路线距离和直线距离必须有不同标签。
4. 定义步行时长格式化函数，例如 `步行约 8 分钟`。
5. 覆盖全部阶段三稳定活动类别。

验收：

- 每个 `ActivityCategory` 都有 POI 映射。
- `MUSEUM` 能覆盖 `MUSEUM`、`ART_MUSEUM`、`GALLERY`。
- `CAFE` 对 `CAFé` 编码风险有处理和测试；若最终不用 `CAFé`，必须说明原因。
- 距离和步行时长格式化测试通过。

### P2：封装 Map Kit 地点搜索服务

实现内容：

1. 引入官方 `@kit.MapKit` 中的 `site` 和必要类型。
2. 将阶段一位置转换为 `mapCommon.LatLng`。
3. 调用 `site.nearbySearch(context, params)` 或官方 API 23 推荐签名。
4. 归一化 `NearbySearchResult.sites` 为页面模型。
5. 分类错误码 `401`、`1002600004`、`1002603001` 和通用异常。

验收：

- 页面和普通展示组件不直接调用 `site.nearbySearch`；路线地图预览组件可按官方文档导入 `MapComponent` / `mapCommon`。
- 服务层对空结果和错误码有稳定输出。
- 不吞掉错误码；完成报告中列出真实或 mock 验证。

### P3：封装 Map Kit 步行路线服务

实现内容：

1. 引入官方 `@kit.MapKit` 中的 `navi` 和必要类型。
2. 将阶段一位置转换为 `RouteParams.origins`，将 `Site.location` 转换为 `RouteParams.destination`。
3. 调用 `navi.getWalkingRoutes(context, params)` 或官方 API 23 推荐签名。
4. 取 `RouteResult.routes[0]` 作为 MVP 路线。
5. 归一化路线距离、步行时间和折线：
   - 优先使用 `Route.overviewPolyline`。
   - `overviewPolyline` 缺失时合并 `RouteStep.roads[].polyline`。
   - 路线距离和时长优先从 `RouteStep.distance/duration` 聚合；缺失时从 `RouteRoad.distance/duration` 聚合。
6. 分类错误码 `401`、`1002600003`、`1002600004`、`1002600006`、`1002600007`、`1002602002`、`1002602004`、`1002602005`、`1002602006` 和通用异常。

验收：

- 页面和组件不直接调用 `navi.getWalkingRoutes`。
- 路线服务对无路线、不可导航、配额/QPS、鉴权失败有稳定输出。
- 不用直线距离估算步行时间。
- 折线缺失时能优雅降级，不阻塞地点列表。

### P4：实现 Places ViewModel 状态机

实现内容：

1. 接收 `StageFourSelectionContract` 和当前位置。
2. 负责首次地点查询、路线查询、重试、扩大半径重试。
3. 管理 `loading/success/empty/error/serviceUnavailable/locationUnavailable/routePartial/routeUnavailable` 状态。
4. 查询期间避免重复并发请求；路线查询必须限制并发。
5. 地点成功但路线部分失败时，保留地点列表，单项显示路线不可用或直线距离兜底。
6. 选择合同失效时返回首页或显示不可用态。

验收：

- ViewModel 测试覆盖地点成功、路线成功、路线部分失败、无结果、错误、位置缺失、重试。
- 不依赖真实 Map 服务即可跑通核心测试。

### P5：接入首页 CTA 到地点流程

实现内容：

1. 首页已选活动后点击具体 CTA，进入地点流程。
2. 传递 `StageFourSelectionContract` 和当前位置。
3. 未选活动时保持阶段三禁用或提示行为。
4. 若新增 `PlacesPage.ets`，同步注册 `main_pages.json`。

验收：

- `查看附近书店` 等具体 CTA 不再只是阶段三轻提示。
- 活动选择、天气上下文、当前位置在地点页可消费。
- 阶段一定位失败、阶段二天气失败、阶段三首页状态不回归。

### P6：实现附近地点页 UI 与路线折线预览

实现内容：

1. 页面头部展示活动名和天气上下文。
2. 成功态展示地点列表、步行时间、路线距离。
3. 选中地点后展示路线折线预览；使用普通元服务页面内的 `MapComponent` 和 `addPolyline`。
4. 空态、失败态、服务不可用态、位置不可用态、路线不可用态有清晰动作。
5. `restrictOutdoor` 为 true 时显示短距离/室内优先提示。
6. 保持当前首页视觉体系，不做大范围 UI 重构。

验收：

- 地点卡显示名称、地址、步行时间、路线距离和稳定类型；路线失败时明确降级。
- 路线折线只在普通元服务页面内展示，不出现在卡片或 Live 能力中。
- 不出现正式导航、驾车/骑行/公交路线、营业时间、评分等未验证字段。
- 页面在小屏下可滚动，底部动作不遮挡列表。

### P7：验证与回报

必须执行：

```powershell
cd D:/code/WhereGoing/Application
node 'D:\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js' assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug --no-daemon --info
```

按工程实际执行相关测试。若测试命令不存在，必须说明缺口。

检查设备：

```powershell
D:\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe list targets
```

如有设备或模拟器，必须验证：

1. 首页选择书店 -> 点击 `查看附近书店` -> 地点页加载。
2. 至少一个类别返回列表或明确服务侧错误。
3. 至少一个地点成功返回 `navi.getWalkingRoutes` 路线，展示步行时间、路线距离和路线折线。
4. 路线不可用、配额/QPS 或起终点不可导航时，地点列表仍可用并明确降级。
5. 无结果或错误状态可重试。
6. 未出现正式导航、驾车/骑行/公交路线或营业实时信息。

如 Map 服务未开通、鉴权失败或设备不可用，应报告为环境/配置阻塞，不得声称完整通过。

## 禁止事项核验清单

完成前必须自行搜索并回报结果：

| 搜索项 | 预期 |
| --- | --- |
| `ohos.permission.LOCATION` | 不应新增 |
| `getWalkingRoutes` | 只能出现在路线服务层、相关 mock/test 或任务允许的调用位置 |
| `getDrivingRoutes` / `getCyclingRoutes` / `getTransitRoutes` | 不应出现导入或调用 |
| `导航` / `开始导航` | 不应作为正式导航能力出现 |
| `FormExtensionAbility` / `LiveFormExtensionAbility` / `Live View` | 不应接入 |
| `petalMaps` | 若出现，必须有可选增强说明和真机验证；不得替代应用内列表和路线预览 |
| `WeatherDecisionEngine` 修改 | 原则上不应修改 |

## 阶段四验收标准

| 验收项 | 通过标准 |
| --- | --- |
| 构建 | `entry` debug HAP 构建成功 |
| 首页入口 | 已选活动 CTA 可进入附近地点流程 |
| 合同消费 | 使用 `StageFourSelectionContract`，不重新计算天气或活动 |
| 地点搜索 | 使用 Map Kit `site.nearbySearch`，参数符合官方文档 |
| 步行路线 | 使用 Map Kit `navi.getWalkingRoutes`，参数和错误处理符合官方文档 |
| 路线折线 | 使用 `Route.overviewPolyline` 或 `RouteRoad.polyline`，并通过普通页面 MapComponent 展示 |
| POI 映射 | 稳定类别全部覆盖并测试 |
| 列表展示 | 名称、地址、步行时间、路线距离可见；路线失败时有降级 |
| 错误处理 | 无结果、服务不可用、路线不可用、参数错误、通用失败、位置缺失有状态 |
| 权限边界 | 不新增精确定位、后台定位、地理围栏 |
| 能力边界 | 不显示正式导航、驾车/骑行/公交路线、营业实时信息 |
| 测试 | POI 映射、路线归一化、折线合并、错误分类、ViewModel 状态流转有聚焦测试 |
| 回报 | 提供修改文件、验证命令、关键输出、未验证风险 |

## 完成回报格式

```markdown
# 阶段四结果

## 1. 修改文件
| 文件 | 职责 | 说明 |
| --- | --- | --- |

## 2. 实现内容
- 

## 3. API 与权限核验
- Map Kit API：
- POI 类型：
- navi 步行路线：
- MapComponent 折线：
- 权限变化：
- 明确未实现：

## 4. 验证结果
| 命令或场景 | 结果 | 关键输出/阻塞原因 |
| --- | --- | --- |

## 5. 禁止事项搜索结果
| 检查项 | 结果 |
| --- | --- |

## 6. 剩余风险
- 

## 7. 交给下一阶段的合同
- 
```

## 可直接复制给 Claude Code 的提示词

```text
你是「等会儿去哪」项目的阶段四实现子 Agent。请只负责代码实现、必要测试和运行验证，不重新定义产品需求。

目标：在 HarmonyOS 6.1.0 / API 23 元服务中，实现“首页选中活动 -> 查看附近具体地点 -> 附近地点列表 -> 步行路线预览”的 MVP 闭环。使用阶段三已有 StageFourSelectionContract 和阶段一当前位置，通过 Map Kit site.nearbySearch 查询稳定 POI 类型，通过 navi.getWalkingRoutes 计算步行路线，列表展示地点名称、地址/区域、步行时间、路线距离，并在普通元服务页面内用 MapComponent/addPolyline 展示路线折线。不要实现正式导航、驾车/骑行/公交路线、桌面卡片、LiveForm、Live View、精确定位或后台定位。

开始前必须读取：
- D:/code/WhereGoing/AGENTS.md
- D:/code/WhereGoing/docs/product/2026-05-31-stage-4-nearby-places-implementation-task.md
- D:/code/WhereGoing/docs/product/2026-05-26-product-baseline.md
- D:/code/WhereGoing/docs/product/2026-05-26-technical-feasibility.md
- D:/code/WhereGoing/docs/product/2026-05-26-page-state-and-mvp-plan.md
- D:/code/WhereGoing/docs/product/2026-05-28-stage-3-home-weather-ui-implementation-task.md
- D:/code/WhereGoing/Application/entry/src/main/ets/model/HomeWeatherState.ets
- D:/code/WhereGoing/Application/entry/src/main/ets/viewmodel/HomeWeatherViewModel.ets
- D:/code/WhereGoing/Application/entry/src/main/ets/model/LocationState.ets
- D:/code/WhereGoing/Application/entry/src/main/ets/viewmodel/LocationViewModel.ets
- D:/code/WhereGoing/Application/entry/src/main/ets/pages/Index.ets

必须用 harmony-next 官方离线参考核验：
- site（地点搜索）.md
- POI类型值.md
- MapComponent（地图组件）.md
- MapComponentController.md
- MapPolyline.md
- mapCommon（地图属性模型）.md
- petalMaps（拉起地图应用）.md
- navi（路径规划）.md

编码前先回报：
1. 当前分支和 git status --short --branch。
2. 已读取的文档和关键代码。
3. 预计创建或修改的精确文件路径。
4. 每个文件的职责。
5. 本任务明确不触碰的范围。

实现要求：
1. 建立 ActivityCategory 到官方 POI 类型的纯函数映射，并用测试覆盖。BOOKSTORE -> BOOKSTORE，CAFE -> CAFé/COFFEE_TEA，CINEMA -> CINEMA，MUSEUM -> MUSEUM/ART_MUSEUM/GALLERY，PARK -> PARK，ATTRACTION -> TOURIST_ATTRACTION，SHOPPING_CENTER -> SHOPPING_CENTER，LIBRARY -> LIBRARY。
2. 新增地点搜索模型、步行路线模型、服务、ViewModel 和附近地点 UI。保持 MVVM，普通展示组件不得直接调用 site/navi。
3. 使用 site.nearbySearch 查询附近地点，默认半径建议 3000 米，无结果可扩大到 5000 米，pageSize 10 或 15。
4. 使用 navi.getWalkingRoutes 为首屏可见地点计算步行路线；只能显示 navi 返回的步行时间和路线距离，不得用直线距离估算。
5. 使用 Route.overviewPolyline 或 RouteRoad.polyline 在普通页面 MapComponent 中绘制路线折线。
6. 覆盖 loading/success/empty/error/locationUnavailable/serviceUnavailable/routePartial/routeUnavailable 状态。
7. 分类处理地点和路线错误码，包括 401、1002600003、1002600004、1002600006、1002600007、1002603001、1002602002、1002602004、1002602005、1002602006 和通用异常。
8. 不新增 ohos.permission.LOCATION，不调用驾车/骑行/公交路线，不显示正式导航、营业时间、评分。

完成后必须运行 entry 构建和相关测试；如设备或 Map 服务配置不可用，明确报告阻塞，不能声称完整通过。按任务单的“完成回报格式”输出结果。
```
