# 等会儿去哪 - 技术可行性矩阵

## 文档状态

| 项目 | 内容 |
| --- | --- |
| 文档日期 | 2026-05-26 |
| 目标平台 | HarmonyOS 6 元服务 |
| 工程目标 API | 6.1.0(23) |
| 用途 | 作为能力接入、验证任务和实现任务的技术边界依据 |
| 注意 | 支持结论来自 API 文档；服务启用、鉴权、配额与真机表现仍需工程验证 |

## 当前工程事实

| 检查项 | 证据文件 | 结论 |
| --- | --- | --- |
| 元服务类型 | `Application/AppScope/app.json5` | `bundleType` 为 `atomicService` |
| 目标与兼容版本 | `Application/build-profile.json5` | 均为 `6.1.0(23)` |
| 设备范围 | `Application/entry/src/main/module.json5` | 当前声明 `phone` |
| Stage 模型入口 | `Application/entry/src/main/ets/entryability/EntryAbility.ets` | 使用 `UIAbility` |
| 页面资产 | `Application/entry/src/main/resources/base/profile/main_pages.json` | 页面列表为空；入口加载的 `pages/Index` 未发现 |
| 当前权限 | `Application/entry/src/main/module.json5` | 仅声明 `ohos.permission.INTERNET` |
| 目标业务接入 | `Application/entry/src/main/**` | 未发现 Location、Weather、Map 或 Form 业务实现 |
| 模板遗留 | `Application/cloud_objects`、`CloudProgram`、现有字符串/截图 | 属于云开发样板，对核心 MVP 暂无直接依赖 |

## 总体技术判断

1. 工程类型和 API 版本适合承载目标元服务，但业务实现接近空白，应按新产品主流程建设。
2. Location Kit、Weather Service Kit、Map Kit 地点搜索/地图组件/路径规划、Form Kit 普通卡片均有 API 23 元服务支持依据。
3. 能力“文档支持”不等于工程已具备：天气与地图服务存在开发者侧配置、鉴权、配额和设备验证门槛。
4. MVP 可依赖位置、天气和地点直线距离；步行耗时具备 API 可能性，但须作为通过验证后的增强项。
5. 卡片首版不应承担首次定位授权、地点搜索或地图交互，应消费已有有效结论并引导打开普通元服务页面。

## 技术可行性矩阵

| 功能 | 需要的 Kit / API | 元服务支持依据 | 用户权限需求 | 使用位置 | MVP 决策 | 风险与需验证项 |
| --- | --- | --- | --- | --- | --- | --- |
| 首次获取当前位置 | Location Kit `geoLocationManager.getCurrentLocation` | API 11+ 支持元服务 | `ohos.permission.APPROXIMATELY_LOCATION`；精确位置体验需同时考虑 `ohos.permission.LOCATION` | 普通元服务页面 | 纳入 | 拒绝、位置开关关闭、超时、模糊位置质量 |
| 定位状态检查 | Location Kit 位置开关/错误结果 | API 文档提供错误状态 | 与定位调用一致 | 普通元服务页面 | 纳入 | 需为错误码提供 UI 兜底 |
| 实况天气 | Weather Service Kit `weatherService.getWeather`, `CURRENT` | API 12+ 支持元服务 | 依赖已取得位置坐标与网络 | 首页、卡片数据来源 | 纳入 | `Capability is not configured` 服务配置风险 |
| 逐小时变化 | `HOURLY` | API 12+ 支持元服务 | 同上 | 首页 | 纳入 | 推荐规则需限制结论精度 |
| 分钟级降水 | `MINUTE` | API 12+ 支持元服务 | 同上 | 雨天首页 | 纳入但可缺失 | 无短期降水时字段可能不返回 |
| 天气预警 | `ALERTS`, `WeatherAlert` | API 12+ 支持元服务 | 同上 | 首页、卡片 | 纳入 | 需确定覆盖普通推荐的等级/类型 |
| 天气指数 | `INDICES`, 如防晒、旅游、运动指数 | API 12+ 支持元服务 | 同上 | 首页规则输入 | 选择性纳入 | 指数是否稳定返回需验证 |
| AQI / 霾判断 | `current.aqi`、`hourly.aqi`、霾类 `ConditionType` | AQI 字段可选，天气现象支持元服务 | 同上 | 首页、卡片 | 纳入降级模型 | AQI 缺失时不能显示具体数值或等级 |
| 雾 / 能见度判断 | `condition`、`visibility`、预警 | 支持元服务 | 同上 | 首页 | 纳入 | 产品阈值待确认 |
| 日落和日照窗口 | `DAILY.sun.sunset`、`uvIndex` | 支持元服务 | 同上 | 晴天首页 | 纳入 | 晴天文案规则和时区转换需验证 |
| 城市名称显示 | `CITY` | API 23 且 Stage 模型支持元服务 | 同上 | 首页顶部 | 可纳入 | 仅 API 23；处理不可用降级 |
| 附近地点查询 | Map Kit `site.nearbySearch` | API 11+ 支持元服务，仅 Stage | 使用定位数据；另有开发者侧 Map 服务配置 | 普通页面 | 纳入 | Map 服务启用、鉴权、分类结果覆盖 |
| 地点详情 | Map Kit `site.searchById` | API 11+ 支持元服务，仅 Stage | 同上 | 普通页面 | 纳入或简化为列表入口 | 需依据列表返回字段确定必要性 |
| 地点直线距离 | Map Kit `Site.distance`，或 Location 距离能力 | `Site.distance` 属地点响应；Location 距离 API 20+ 支持元服务 | 同上 | 附近列表 | 纳入 | 明确展示为距离而非步行距离 |
| 普通地图展示 | Map Kit `MapComponent` | API 11+ 支持元服务，仅 Stage | 开发者侧 Map 配置 | 普通页面 | 待验证后纳入闭环 | 地图加载、坐标、鉴权、性能 |
| 步行路线与耗时 | Map Kit `navi.getWalkingRoutes` | API 11+ 支持元服务，仅 Stage；路线结果包含距离/时长 | 开发者侧 Map 配置与位置 | 附近页增强 | 不纳入基础 MVP 承诺 | 配额、延迟、失败降级、服务配置；中国大陆覆盖需实测 |
| 拉起地图应用 | Map Kit `petalMaps` | 文档提供 API 15+ 能力；需专项确认元服务调用场景 | 无新增用户权限依据 | 普通页面增强 | 待验证 | 设备差异和元服务跳转行为 |
| 普通桌面卡片 | Form Kit `FormExtensionAbility` | API 11+ 支持元服务，仅 Stage | 不应触发首次定位授权 | 桌面卡片 | 纳入 | 尺寸、更新、缓存与无数据状态 |
| 互动卡片 | `LiveFormExtensionAbility` | API 20+ 支持元服务，仅 Stage | 不新增首版权限 | 桌面卡片增强 | 暂不实现 | 存在禁止 API 清单；`sceneMap` 受限 |
| Live View | Live View 能力 | 非本产品能力基础 | 不适用 | 不使用 | 排除 | 不应形成依赖 |

## 权限与能力配置边界

### 用户权限

| 权限 | 当前工程状态 | 产品用途 | 实现前要求 |
| --- | --- | --- | --- |
| `ohos.permission.INTERNET` | 已声明 | 天气、地图网络数据 | 保留并核验 |
| `ohos.permission.APPROXIMATELY_LOCATION` | 未声明 | 获取当前位置基础能力 | 定位任务必须设计申请理由与拒绝态 |
| `ohos.permission.LOCATION` | 未声明 | 精确位置及更可靠附近结果 | 是否强请求需由定位策略确认；不得隐含申请 |

### 开发者侧服务门禁

| 服务 | 文档证据暴露的失败类型 | 实现门禁 |
| --- | --- | --- |
| Weather Service Kit | `1011900001 Capability is not configured` | 确认项目具备天气服务调用资格并可返回目标数据集 |
| Map Kit `site` / `navi` / 地图 | 鉴权失败、Map permission 未启用、配额/QPS/付费包等错误 | 确认 Map 服务启用、认证、额度、测试位置返回质量 |
| Form Kit | 需要扩展能力和卡片 profile 配置 | 确认实际支持尺寸和更新策略 |

## 数据合同与降级约束

| 数据 | 正常使用 | 缺失或失败时要求 |
| --- | --- | --- |
| 当前位置 | 天气与附近地点请求的输入 | 显示定位失败/授权引导，不伪造当地结果 |
| `minute` | 精确表达雨势减弱窗口 | 改用小时级或一般降雨表述 |
| `hourly` | 判断未来 1-2 小时变化 | 仅显示当前状态或数据不可用提示 |
| `aqi` | 表达空气质量等级/数值 | 可依据霾天气现象表达“空气不佳”，不显示具体等级 |
| `alerts` | 覆盖普通推荐并提示安全 | 无预警不等于无任何体感限制，仍依据现象判断 |
| `Site.distance` | 地点列表展示直线距离 | 不显示步行时间或路线信息 |
| 步行路线结果 | 后续增强显示步行耗时 | 失败时回退到直线距离，不影响地点列表 |
| 卡片缓存摘要 | 显示最近一次有效结论 | 无摘要时提示打开元服务获取本地建议 |

## 坐标与页面承载风险

1. Location Kit 文档明确位置能力仅支持 WGS-84 坐标系。
2. Map Kit 地点搜索、地图组件与外部地图入口需要在接入验证中确认坐标输入和显示是否需要转换或指定坐标类型。
3. 普通元服务页面适合作为定位、天气、地点搜索和地图交互承载页面。
4. 卡片只承载压缩后的状态摘要及打开页面入口；首次定位授权只能在普通页面发起。
5. 互动卡片禁止 API 清单包含地图场景能力限制，不能作为主地图方案。

## 实现前门禁

| 门禁编号 | 验证内容 | 通过标准 | 未通过处置 |
| --- | --- | --- | --- |
| G1 | 元服务工程入口和页面基础可运行 | 可启动普通页面并展示静态占位状态 | 先修复工程基础，不进入 Kit 接入 |
| G2 | 定位授权和位置获取 | API 23 真机/受支持环境可获得位置，并覆盖拒绝/关闭/失败 | 停止天气与地点集成 |
| G3 | Weather 服务 | 能返回至少实况、逐小时、分钟降水或其空值语义、预警、必要日照字段 | 调整数据合同或停止推荐实现 |
| G4 | Map 地点查询 | 获批 POI 类别至少验证核心类别的正常/无结果路径，并返回距离 | 附近页不得进入实现或需降级范围 |
| G5 | Map 地图/路线增强 | 地图显示及步行耗时各自独立验证 | 未通过不影响基础 MVP；不显示耗时 |
| G6 | Form 卡片 | 确定真实尺寸、数据刷新和打开元服务路径 | 卡片延期，不阻塞主页面 MVP |

## 官方依据路径

以下均为本地官方参考库路径，后续子 Agent 必须优先复核相关段落：

| 能力 | 依据路径 |
| --- | --- |
| Weather Service Kit | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/weatherService（天气数据服务）.md` |
| Location Kit | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/modules/ohos/@ohos.geoLocationManager (位置服务).md` |
| Map 地点搜索 | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/site（地点搜索）.md` |
| Map 路径规划 | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/navi（路径规划）.md` |
| Map 组件 | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/components/MapComponent（地图组件）.md` |
| 外部地图入口 | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/petalMaps（拉起地图应用）.md` |
| POI 分类 | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/topics/misc/POI类型值.md` |
| 普通卡片 | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/modules/ohos/@ohos.app.form.FormExtensionAbility (FormExtensionAbility).md` |
| 互动卡片 | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/modules/ohos/@ohos.app.form.LiveFormExtensionAbility  (LiveFormExtensionAbility).md` |
| 卡片配置 | `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/guides/配置ArkTS卡片的配置文件.md` |

## 工程资产处理建议

| 资产 | 建议 |
| --- | --- |
| `Application` | 作为正式元服务工程基础，后续实现集中于该模块 |
| `CloudProgram` / `cloud_objects` | MVP 不依赖；是否移除需另行批准，不作为功能实现前提 |
| `stitch_wait_go_service` | 保留为视觉参考，不直接作为 ArkUI 页面或真实卡片尺寸证明 |

