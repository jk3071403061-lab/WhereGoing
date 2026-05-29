# 等会儿去哪 - 阶段一缺陷修复实现任务单

## 任务定位

| 项目 | 内容 |
| --- | --- |
| 阶段 | 阶段一返修 |
| 任务名称 | 定位闭环编译修复与权限恢复状态修复 |
| 执行者 | Claude Code 实现子 Agent |
| 任务性质 | 仅编写/修改代码、必要测试并运行验证 |
| 目标工程 | `D:/code/WhereGoing/Application` |
| 进入依据 | 阶段一独立验收报告结论为 `FAIL` |
| 进入阶段二条件 | 修复后重新由独立测试 Agent 验收；未经通过不得进入阶段二 |

## 子 Agent 强制指令

1. 本任务只修复阶段一已经实现但未通过验收的代码，不重新做产品设计、不编写调研文档、不启动其他 Agent。
2. 必须使用 `harmony-next` skill 校验 HarmonyOS API 23 的权限 API、Location Kit 和 ArkUI 状态管理用法；不得凭经验猜类型或签名。
3. 保持 MVVM 结构：页面负责渲染和用户事件，ViewModel 负责页面状态转换，Service 负责一次定位与底层错误归类，Model 负责状态/结果合同。
4. 开始修改前，先报告预计修改文件及每个文件的修复目的；仅在本文授权范围内写入。
5. 完成后必须实际执行 `entry` 构建验证；无成功构建不得声称返修完成。

## 必须读取的输入

### 需求与原任务

1. `D:/code/WhereGoing/docs/product/2026-05-26-stage-1-entry-location-implementation-task.md`
2. `D:/code/WhereGoing/docs/product/2026-05-26-product-baseline.md`
3. `D:/code/WhereGoing/docs/product/2026-05-26-page-state-and-mvp-plan.md`

### 当前实现与失败证据

1. `D:/code/WhereGoing/Application/entry/src/main/ets/model/LocationState.ets`
2. `D:/code/WhereGoing/Application/entry/src/main/ets/service/LocationService.ets`
3. `D:/code/WhereGoing/Application/entry/src/main/ets/viewmodel/LocationViewModel.ets`
4. `D:/code/WhereGoing/Application/entry/src/main/ets/pages/Index.ets`
5. `D:/code/WhereGoing/Application/entry/src/main/module.json5`
6. `D:/code/WhereGoing/Application/.hvigor/outputs/build-logs/build.log`

### 官方参考

1. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/modules/ohos/@ohos.abilityAccessCtrl (程序访问控制管理).md`
2. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/modules/ohos/@ohos.geoLocationManager (位置服务).md`
3. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/guides/@ObservedV2与@Trace：类属性变化观测.md`
4. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/guides/状态管理V1-V2迁移指导.md`
5. `C:/Users/DELL/.codex/skills/harmony-next/references/JsEtsAPIReference/errors/编译错误码.md`

## 已确认的验收失败事实

当前静态功能范围基本正确，且未发现越界功能。本轮不能推倒重写页面或扩大功能面，应聚焦关闭以下缺陷。

| 编号 | 严重性 | 失败事实 | 证据位置 |
| --- | --- | --- | --- |
| D1 | 阻断 | `entry` 在 `CompileArkTS` 阶段失败，页面不可运行 | `Application/.hvigor/outputs/build-logs/build.log` |
| D1-A | 阻断 | `@kit.AbilityKit` 无顶层导出 `GrantStatus` | `LocationViewModel.ets:1` |
| D1-B | 阻断 | `UIAbilityContext` 不存在 `getApplicationInfo()` | `LocationViewModel.ets:33` |
| D1-C | 阻断 | 权限名称使用 `string` / `string[]`，不匹配 `Permissions` / `Permissions[]` | `LocationViewModel.ets:38,52` |
| D1-D | 阻断 | 权限请求 Promise 结果类型因调用签名不成立而编译失败 | `LocationViewModel.ets:51` |
| D1-E | 阻断 | V1 `@State` 不允许持有 `@ObservedV2` 装饰类实例 | `Index.ets:8` |
| D2 | 严重 | 定位调用返回权限错误时，页面进入普通失败态而非重新授权态 | `LocationService.ets:62` 与 `LocationViewModel.ets` 的状态转换 |
| D3 | 风险 | `getContext` 产生 deprecated 警告 | `Index.ets:11` |
| D4 | 验收缺口 | 没有覆盖定位状态与权限恢复行为的专项测试证据 | `entry/src/test`、`entry/src/ohosTest` 仅有模板测试 |

## 本轮修复目标

修复 Agent 必须交付以下结果：

1. `entry` 模块可通过 ArkTS 编译与构建。
2. 授权申请逻辑使用 API 23 支持的权限类型和上下文访问方式。
3. UI 状态绑定使用 SDK 支持的状态管理组合，同时保持 MVVM 职责分离。
4. 当定位调用因权限丢失失败时，界面回到可重新授权的状态闭环。
5. 在不增加后续能力的前提下，为返修路径提供可复查的验证证据。

## 允许修改的文件范围

| 路径 | 允许修改原因 |
| --- | --- |
| `Application/entry/src/main/ets/viewmodel/LocationViewModel.ets` | 修复权限 API 类型、Context 使用、状态转换与 MVVM 交互 |
| `Application/entry/src/main/ets/pages/Index.ets` | 修复 ArkUI 状态绑定组合与已触发的 deprecated Context 访问警告 |
| `Application/entry/src/main/ets/model/LocationState.ets` | 仅在保持既有状态含义的前提下，为可测试性或合同一致性作最小修订 |
| `Application/entry/src/main/ets/service/LocationService.ets` | 仅在错误分类或可测试性确需调整时作最小修订 |
| `Application/entry/src/test/` 或 `Application/entry/src/ohosTest/` | 增加或替换聚焦阶段一状态/权限恢复行为的测试 |
| `Application/entry/src/main/module.json5` | 仅检查/修正阶段一既定模糊位置权限声明，不得增加新权限 |

除非新构建错误直接指向入口注册或资源，以下已通过静态核验的文件不得无理由修改：

- `Application/entry/src/main/resources/base/profile/main_pages.json`
- `Application/entry/src/main/ets/entryability/EntryAbility.ets`
- 页面文案和视觉资源

## 禁止事项

| 禁止事项 | 判定方式 |
| --- | --- |
| 新增 `ohos.permission.LOCATION` 或任何额外敏感权限 | 检查 `module.json5` 与运行时权限常量 |
| 接入天气、活动推荐、地图、地点查询、卡片、路线或导航 | 搜索 Kit 导入和业务模块 |
| 接入持续定位、后台定位或地理围栏 | 检查 Location 调用方式与新增配置 |
| 将权限/定位逻辑搬进页面以绕过 ViewModel 修复 | 检查 MVVM 职责边界 |
| 通过删除关键状态或隐藏错误来使构建通过 | 对照七种页面状态和重试路径 |
| 在无设备验证时宣称交互已经实机通过 | 检查验证回报证据 |

## 官方 API 约束与修复要求

### 1. 权限 API 类型修复

官方 `abilityAccessCtrl` 参考已给出以下 API 约束，修复代码必须与 SDK 编译结果一致：

| API 点 | 官方约束 | 当前错误 | 修复验收要求 |
| --- | --- | --- | --- |
| 权限名类型 | `Permissions`，权限列表为 `Array<Permissions>` | 当前定义为 `Array<string>` | 模糊位置权限常量使用 SDK 接受的 `Permissions` 类型 |
| 校验授权 | `checkAccessToken(tokenID: number, permissionName: Permissions): Promise<GrantStatus>` | `string` 参数触发类型错误 | 校验调用可编译，且只校验模糊位置权限 |
| 授权状态类型 | 文档示例使用 `abilityAccessCtrl.GrantStatus` | 错误从 Kit 顶层导入 `GrantStatus` | 不再使用无效顶层导入 |
| 发起授权 | `requestPermissionsFromUser(context, permissionList: Array<Permissions>): Promise<PermissionRequestResult>` | 参数类型导致 Promise 重载不成立 | Promise 或回调方案均可，但必须以 API 23 编译通过为准 |
| token 来源 | `ApplicationInfo.accessTokenId` | 调用不存在的 `getApplicationInfo()` | 使用目标 SDK 支持的 `UIAbilityContext` 应用信息访问方式 |

额外行为约束：

1. 只申请 `ohos.permission.APPROXIMATELY_LOCATION`。
2. 首次未点击按钮前不得申请权限或发起定位。
3. 已授权时允许直接进入单次定位。
4. 被拒绝时必须进入 `permissionDenied`，提供重新授权路径。

### 2. ArkUI 状态管理修复

构建日志和官方编译错误文档已经确认：V1 `@State` 成员不能持有 `@ObservedV2` 类实例。

修复 Agent 可选择下列一种最小一致方案，但不得混用出一个仅静态好看、无法刷新的状态模型：

| 允许方案 | 必须保持的条件 |
| --- | --- |
| 以状态管理 V2 完成页面与 `@ObservedV2` ViewModel 的观察关系 | 页面和 ViewModel 使用兼容的 V2 组合；点击和异步定位后 UI 确实刷新 |
| 将 ViewModel 调整为与现有 V1 页面兼容的可观察模型 | 仍保留独立 ViewModel，且七类状态更新能够触发界面刷新 |

必须验收：

1. 不再出现 `The type of the '@State' property can not be a class decorated with '@ObservedV2'`。
2. 页面不直接承接权限判断或定位错误归类来规避状态绑定问题。
3. 异步状态变化可见：授权中、定位中、成功或失败状态可由页面呈现。
4. 如调整 V1/V2 方案，应在回报中说明选择及对应的官方参考依据。

### 3. 权限被撤销后的恢复状态

当前 `LocationService` 已将错误码 `201` 分类为 `LocationErrorType.PERMISSION_DENIED`。修复必须补全 ViewModel 的消费规则：

| 触发 | 当前风险 | 预期行为 |
| --- | --- | --- |
| 用户此前授权，后在系统设置撤销权限，再触发重新定位 | 定位错误可能被当成普通失败，重试持续失败 | ViewModel 将 `PERMISSION_DENIED` 映射回 `PageState.PERMISSION_DENIED` |
| 用户在拒绝态点击恢复动作 | 若继续直接定位则无法恢复 | 再次进入可用的授权流程，或按 API 支持方式引导恢复授权 |

本修复不要求新增系统设置跳转能力；只要求状态分类和重新授权路径正确可达。

### 4. Context 警告处理

`Index.ets` 当前因 `getContext` 出现 deprecated 警告。由于本轮必须修改该文件修复状态绑定，应同步采用 API 23 官方示例所支持的宿主 Context 获取方式，避免保留已知警告。若 SDK 对替代方式存在限制，需在回报中给出编译证据和保留理由。

## MVVM 架构边界

| 模块 | 保留责任 | 不允许承担 |
| --- | --- | --- |
| `model/LocationState.ets` | 枚举、位置结果、错误与 UI 状态合同 | 权限请求、UI 渲染 |
| `service/LocationService.ets` | 一次定位、位置服务可用性、底层定位错误归类 | 页面状态、权限弹窗、天气请求 |
| `viewmodel/LocationViewModel.ets` | 权限请求、调用服务、映射 UI 状态、重试/重新定位动作 | ArkUI 布局、后续天气/地点业务 |
| `pages/Index.ets` | 渲染 ViewModel 状态与转发点击操作 | SDK 权限判断、底层错误码分类、直接定位调用 |

## 编码任务顺序

### R1：关闭权限 API 编译错误

修改目标：

- `LocationViewModel.ets`

要求：

1. 依据官方 `abilityAccessCtrl` 文档与实际 SDK 修正权限相关 import 和类型。
2. 修正 `tokenId` 的获取方式。
3. 修正授权检查与运行时申请调用，使其可由 API 23 SDK 编译。
4. 维持仅请求模糊位置权限的边界。

完成标志：

- 构建日志中不再出现 D1-A 至 D1-D 对应错误。

### R2：关闭页面状态绑定编译错误和 Context 警告

修改目标：

- `Index.ets`
- 必要时以最小范围配合修改 `LocationViewModel.ets`

要求：

1. 选用一套一致的 V1 或 V2 状态管理关系，并说明选择。
2. 页面继续读取 ViewModel 状态并触发其动作；不得将业务判断下沉到页面。
3. 替换已知 deprecated 的 Context 获取方式，或提交无法替换的编译证据。

完成标志：

- 不再出现 D1-E 对应错误。
- 不再保留可避免的 `getContext` deprecated 警告。
- 异步状态切换能够在页面呈现。

### R3：修复权限失效后的状态闭环

修改目标：

- `LocationViewModel.ets`
- 仅在必要时修改 `LocationService.ets` 或状态合同

要求：

1. 定位调用抛出 `LocationErrorType.PERMISSION_DENIED` 时进入 `PageState.PERMISSION_DENIED`。
2. 该状态的恢复动作能够重新走授权流程。
3. 位置关闭/服务不可用仍保持 `LOCATION_UNAVAILABLE`，一般失败仍保持 `LOCATION_ERROR`。

完成标志：

- 权限错误、服务不可用与一般失败的 UI 路径不再混淆。

### R4：增加验证证据并完成构建

修改目标：

- 仅与阶段一状态和权限逻辑直接相关的测试文件，若当前测试框架可运行

要求：

1. 优先对 ViewModel 状态转换进行可控验证，至少覆盖拒绝授权、权限错误回到重新授权态、位置不可用及一般失败的映射。
2. 如定位 SDK 难以在现有测试环境隔离，不得为了测试引入大范围重构；报告测试阻塞，并以构建及设备流程交由测试 Agent 再验。
3. 构建必须实际运行并成功。

完成标志：

- 有构建成功输出。
- 有测试结果，或明确记录为何相关交互只能待设备重验。

## 修复后验证要求

### 必须执行的构建命令

在 `D:/code/WhereGoing/Application` 下执行：

```powershell
node 'D:\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js' assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug --no-daemon --info
```

通过条件：

- 命令退出码为 `0`。
- `:entry:default@CompileArkTS` 不再报错。

### 必须进行的静态回归检查

| 检查项 | 通过条件 |
| --- | --- |
| 权限声明 | 仍只有本阶段原有权限范围，不新增精确位置权限 |
| 权限调用 | 只运行时申请 `ohos.permission.APPROXIMATELY_LOCATION` |
| 越界能力 | 未引入 Weather、Map、Form、LiveForm、Live View、路线或持续定位 |
| MVVM 职责 | 页面未直接调用定位 Kit 或自行分类底层错误 |
| 状态路径 | 权限拒绝及定位返回权限失败均可回到重新授权状态 |

### 设备流程验证

若 `hdc list targets` 检测到设备或模拟器，必须验证：

| 场景 | 预期结果 |
| --- | --- |
| 首次进入 | 显示位置用途说明；点击前不发起定位 |
| 允许权限 | 显示处理中状态并进入定位完成交接态 |
| 首次拒绝 | 进入拒绝态并出现重新授权动作 |
| 授权后撤销再定位 | 回到拒绝态，而不是普通定位失败态 |
| 关闭位置服务/定位失败 | 进入可重试的不可用或失败态 |

若无设备，必须报告“构建已验证，运行交互待独立测试 Agent 在设备环境复验”，不得将阶段一标记为最终通过。

## 修复完成的回报格式

实现 Agent 回报必须包含：

```markdown
# 阶段一返修结果

## 1. 修改文件
| 文件 | 修复目的 |
| --- | --- |

## 2. 已关闭缺陷
| 缺陷编号 | 处理方式 | 验证证据 |
| --- | --- | --- |
| D1 |  |  |
| D2 |  |  |
| D3 |  |  |
| D4 |  |  |

## 3. API 与架构说明
- 权限 API 采用的官方类型/调用方式：
- 状态管理 V1/V2 选择及理由：
- MVVM 边界是否保持：

## 4. 验证结果
| 命令或场景 | 结果 | 关键证据 |
| --- | --- | --- |

## 5. 未验证与阻塞项
- 

## 6. 交给独立测试 Agent 的复验重点
- 
```

## 可直接交给 Claude Code 实现 Agent 的提示词

```text
你是「等会儿去哪」HarmonyOS 6 元服务的阶段一缺陷修复实现 Agent。你只负责写代码、补必要测试并运行验证，不负责重新设计需求，也不要启动其他 Agent。

严格按照任务单执行：
D:/code/WhereGoing/docs/product/2026-05-26-stage-1-remediation-implementation-task.md

开始前必须：
1. 读取任务单列出的原始需求、当前失败代码与构建日志。
2. 使用 harmony-next skill 阅读任务单指定的官方参考，核对 API 23 的 abilityAccessCtrl、Location Kit 与 ArkUI 状态管理用法。
3. 先输出你预计修改的精确文件范围和每个文件的修复目的，再开始写入。

实现边界：
1. 修复 `entry` 构建失败：权限类型/上下文/API 签名问题，以及 `@State` 与 `@ObservedV2` 不兼容问题。
2. 修复定位返回权限错误后无法回到重新授权态的问题。
3. 保持 MVVM：Page 仅渲染与转发动作，ViewModel 管理权限和状态，Service 封装一次定位与错误分类，Model 保存合同。
4. 仅保留 `ohos.permission.APPROXIMATELY_LOCATION` 的阶段一策略；禁止添加 `ohos.permission.LOCATION`。
5. 禁止接入天气、地图/地点、卡片、Live View、路线、持续定位或后台定位。
6. 可以增加与阶段一返修直接相关的测试；不得创建产品或调研文档。

完成要求：
1. 实际执行任务单给出的 `entry` 构建命令，以退出码 0 作为最低交付门槛。
2. 可用设备存在时验证首次进入、允许、拒绝、授权后撤销再定位、位置失败/重试流程；没有设备则明确标注待独立测试复验。
3. 按任务单“修复完成的回报格式”汇报改动、缺陷关闭证据、API/状态管理选择、验证结果与剩余风险。
```
