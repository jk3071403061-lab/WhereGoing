# 阶段二日落窗口缺陷修复任务单

创建日期：2026-05-28

适用工程：`D:/code/WhereGoing/Application`

执行角色：阶段二实现 Agent

## 1. 背景与问题

当前阶段二天气链路已经可以成功调用天气 API 并展示天气决策结果，但在夜间出现明显错误文案：

- 当前时间：`2026-05-28 21:29 +08:00`
- 页面城市：`门头沟`
- 页面文案：`日落前还有约 1574 分钟，适合出门走走`
- 页面更新时间：`2026-05-28T13:08:00.000Z`，即北京时间 `2026-05-28 21:08`

`1574` 分钟约等于 `26 小时 14 分钟`，说明系统把未来某一天或错误时区下的日落时间当成了“今日日落前窗口”。这违反阶段二任务单中“当日日落时间可用且尚未日落才输出日落前窗口”的要求。

## 2. 是否属于阶段二职责

属于阶段二职责，必须在阶段二关闭。

依据：

- `2026-05-26-stage-2-weather-decision-implementation-task.md` 要求 `Dataset.DAILY` 用于当日日落/日出。
- 同一任务单要求 `daily.forecast[].sun.sunset` 是“日落窗口，UTC 时间需正确本地化展示”。
- 同一任务单要求“当日日落时间可用且尚未日落”才输出 `日落前还有约 N 分钟`。
- 同一任务单禁止在缺少或不可靠的时间字段时生成超过数据精度的结论。

## 3. 当前代码风险点

### 3.1 决策层只判断“是否未来时间”

文件：`Application/entry/src/main/ets/domain/WeatherDecisionEngine.ets`

当前 `buildSunlightDecision()` 逻辑只判断：

```ts
if (sunsetMs !== null && sunsetMs !== undefined && sunsetMs > now) {
  const mins = Math.round((sunsetMs - now) / 60000);
  headline = `日落前还有约 ${mins} 分钟，适合出门走走`;
}
```

问题：

- 未判断 `sunsetMs` 是否属于当前天气日期。
- 未判断是否已经过了今天日落。
- 未限制“日落前剩余分钟”的合理范围。
- 因此明天、后天或错误时区的日落时间只要大于 `Date.now()`，都会被输出为“日落前还有 N 分钟”。

### 3.2 适配层直接取 daily[0]

文件：`Application/entry/src/main/ets/service/QWeatherMapper.ets`

当前 `firstDay()` 直接返回：

```ts
return payload.daily.daily[0];
```

问题：

- 未按 `now.obsTime`、`now.updateTime` 或 `fetchedAt` 选择“当前天气日期”对应的 daily。
- 如果 API 返回的 `daily[0]` 不是当天，后续日落窗口就会错误。

### 3.3 日出/日落时间解析缺少时区和格式保护

文件：`Application/entry/src/main/ets/service/QWeatherMapper.ets`

当前 `parseDailyTime()` 直接拼接：

```ts
return QWeatherMapper.parseTime(`${date}T${time}:00`, 0);
```

问题：

- QWeather 日出/日落字段可能是 `HH:mm`，也可能在不同代理实现中被转换为完整 ISO 时间。
- 拼接后未显式带入天气地点本地时区偏移。
- 解析失败时返回 `0`，但 `DailySnapshot.sunset` 语义是 `number | null`，失败应返回 `null`，避免把无效值继续传给决策层。

## 4. 修复目标

实现 Agent 必须达成以下目标：

1. 夜间已过当日日落后，不再输出 `日落前还有约 N 分钟`。
2. `daily[0]` 指向明天或非当前天气日期时，不得把它当成今日日落窗口。
3. `sunset` 时间距离当前时间超过合理上限时，不得输出分钟窗口。
4. `sunset` 缺失、格式异常、解析失败时，降级为不含具体时间的晴天建议。
5. 保持阶段二范围，不引入地图、地点、路线、卡片、后台定位或阶段三功能。

## 5. 建议修复方案

### 5.1 在 QWeatherMapper 中选择当前天气日期的 daily

建议新增或调整函数：

- 从 `payload.now.now.obsTime` 优先提取天气观测日期。
- 其次使用 `payload.now.updateTime`。
- 再其次使用 `payload.fetchedAt` 转为本地日期。
- 在 `payload.daily.daily[]` 中查找 `fxDate` 与该日期一致的条目。
- 找不到匹配项时，保守返回 `null`，不要默认使用 `daily[0]` 生成日落时间。

示例策略：

```ts
const referenceDate = extractLocalDate(payload.now.now?.obsTime)
  ?? extractLocalDate(payload.now.updateTime)
  ?? localDateFromTimestamp(payload.fetchedAt);

return daily.find(day => day.fxDate === referenceDate) ?? null;
```

注意：实现时应使用 ArkTS 兼容写法，避免使用已知不兼容语法。

### 5.2 正确解析 daily 日出/日落时间

建议 `parseDailyTime()` 行为：

- `undefined`、空字符串、解析失败：返回 `null`。
- 如果 `time` 已经是完整 ISO 时间，直接解析。
- 如果 `time` 是 `HH:mm`，与 `fxDate` 组合为本地日期时间。
- 如果能从 `obsTime` 或 `updateTime` 提取时区偏移，例如 `+08:00`，组合时应带上该偏移。
- 不要在解析失败时返回 `0`。

建议函数签名可以扩展为：

```ts
private static parseDailyTime(date: string, time: string | undefined, timezoneOffset: string | null): number | null
```

### 5.3 在 WeatherDecisionEngine 中增加日落窗口保护

建议新增私有判断函数，避免在 `buildSunlightDecision()` 中散落复杂条件。

必须满足全部条件才输出 `日落前还有约 N 分钟`：

- `sunsetMs` 非空。
- `sunsetMs > now`。
- `sunsetMs` 与当前天气日期/本地日期一致，或至少不跨到明天。
- 剩余分钟在合理窗口内。建议上限为 `12 * 60` 分钟；更保守可设为 `8 * 60` 分钟。

如果条件不满足：

- headline 使用 `天气晴朗，现在适合出发` 或更保守的当前晴朗建议。
- `timePrecision` 使用 `TimePrecision.CURRENT_STATE`。
- 不展示任何日落前分钟数。

## 6. 必须补充的回归测试

### 6.1 WeatherDecisionEngine.test.ets

至少新增以下测试：

1. `should_NOT_output_sunset_window_after_today_sunset`
   - 构造当前时间晚于 `daily.sunset`。
   - 期望：`DecisionType.SUNLIGHT`，但 headline 不包含 `日落前还有`，`timePrecision` 为 `CURRENT_STATE`。

2. `should_NOT_output_sunset_window_when_sunset_is_tomorrow`
   - 构造 `sunset = now + 26h`。
   - 期望：不输出 `日落前还有`。

3. `should_NOT_output_unreasonable_sunset_minutes`
   - 构造 `sunset = now + 13h` 或更长。
   - 期望：不输出分钟窗口。

4. `should_output_sunset_window_when_today_sunset_is_soon`
   - 构造 `sunset = now + 60min`。
   - 期望：输出日落前窗口。

### 6.2 QWeatherMapper.test.ets

至少新增以下测试：

1. `should_select_daily_matching_current_observation_date`
   - `now.obsTime = 2026-05-28T21:08+08:00`
   - `daily` 数组包含 `2026-05-28` 和 `2026-05-29`
   - 期望选择 `2026-05-28`。

2. `should_not_use_tomorrow_daily_when_today_missing`
   - `now.obsTime = 2026-05-28T21:08+08:00`
   - `daily` 只有 `2026-05-29`
   - 期望 `snapshot.daily === null`，或至少 `snapshot.daily.sunset === null`。

3. `should_parse_daily_sunset_with_timezone_offset`
   - `fxDate = 2026-05-28`
   - `sunset = 18:50`
   - reference offset 为 `+08:00`
   - 期望解析出的时间等价于 `2026-05-28T18:50:00+08:00`。

4. `should_return_null_for_invalid_daily_time`
   - `sunset = ''` 或非法字符串。
   - 期望 `sunset === null`。

## 7. 验证命令

实现完成后必须执行：

```powershell
cd D:/code/WhereGoing/Application
& 'D:/Huawei/DevEco Studio/tools/node/node.exe' 'D:/Huawei/DevEco Studio/tools/hvigor/bin/hvigorw.js' assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug --no-daemon --no-incremental
& 'D:/Huawei/DevEco Studio/tools/node/node.exe' 'D:/Huawei/DevEco Studio/tools/hvigor/bin/hvigorw.js' test --mode module -p product=default -p module=entry@default -p buildMode=debug --no-daemon --no-incremental
```

若设备或模拟器可用，还必须安装并运行，复验：

1. 晚上已过日落时，不显示 `日落前还有 N 分钟`。
2. 白天或日落前合理窗口内，仍可显示正确日落前分钟数。
3. 天气成功态仍显示 headline、evidence、三个活动建议和数据来源。
4. 未新增崩溃日志。

## 8. 验收标准

本缺陷关闭必须同时满足：

- 构建成功。
- 单元测试成功。
- 新增回归测试覆盖夜间、明天 daily、超长窗口、正常日落窗口。
- 晚上实机/模拟器页面不再显示 `日落前还有约 1574 分钟` 这类跨日窗口。
- 不改变阶段一定位权限策略。
- 不新增阶段三能力。

## 9. 禁止事项

实现 Agent 不得：

- 用固定当前城市、固定时区或固定日落时间硬编码规避问题。
- 在 UI 层直接截断文案来掩盖决策层错误。
- 删除日照窗口能力。
- 将所有晴天都降级为普通晴天，从而绕过正常日落窗口。
- 修改 Map、Form、Live View、路线、地点搜索或后台定位相关能力。

## 10. 回报要求

修复完成后，实现 Agent 需要回报：

- 修改文件清单。
- 日落窗口选择与解析规则。
- 新增测试用例清单。
- 构建与测试命令结果。
- 设备复验证据，尤其是夜间页面不再显示跨日日落分钟数。
