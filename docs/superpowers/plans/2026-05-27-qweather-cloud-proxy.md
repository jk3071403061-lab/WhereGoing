# QWeather Cloud Proxy Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the unavailable Weather Service Kit data source with a secure QWeather cloud-function proxy while preserving the application's weather decision contract.

**Architecture:** An AGC cloud object named `weather-proxy` performs authenticated HTTPS calls to QWeather using server environment variables. A typed `cloud_objects` invocation interface exposes its result to the entry module, where a focused mapper converts QWeather payloads to the existing `WeatherSnapshot` model.

**Tech Stack:** HarmonyOS ArkTS, Cloud Foundation Kit cloud objects, AGC CloudProgram TypeScript/Node.js, QWeather HTTPS APIs, Hypium and Node test runner.

---

## File Structure

- Create `CloudProgram/cloudfunctions/weather-proxy/weatherProxy.ts`: validate coordinates, read server configuration, request QWeather endpoints, and return their payload bundle.
- Create `CloudProgram/cloudfunctions/weather-proxy/weatherProxy.test.ts`: unit checks for coordinate/path/config logic independent of live credentials.
- Create `CloudProgram/cloudfunctions/weather-proxy/function-config.json` and `package.json`: deployable cloud object configuration and cloud test command.
- Create `Application/cloud_objects/src/main/ets/weather-proxy/WeatherProxy.ts`: typed generated-interface equivalent used by `cloudFunction.call`.
- Modify `Application/cloud_objects/Index.ets`: export the new cloud object interface.
- Create `Application/entry/src/main/ets/service/QWeatherMapper.ets`: map QWeather response fields and icon/AQI/alert classifications into `WeatherSnapshot`.
- Create `Application/entry/src/test/QWeatherMapper.test.ets`: mapping regression tests.
- Modify `Application/entry/src/main/ets/service/WeatherService.ets`: call the new cloud object and map provider/cloud failures.
- Modify `Application/entry/src/test/WeatherServiceError.test.ets`: cover new cloud/provider error classification.
- Modify `Application/entry/src/test/List.test.ets`: register mapper tests.
- Modify `Application/entry/src/main/ets/pages/Index.ets`: remove unavailable Huawei capability wording.
- Delete `Application/entry/src/main/ets/service/WeatherKitBridge.ets`: eliminate the unavailable Kit dependency.

### Task 1: Cloud Function Contract

- [x] Add `weatherProxy.test.ts` first with assertions that coordinate formatting limits values to QWeather's two-decimal contract, rejects out-of-range locations, and builds required endpoint paths without credentials in query strings.
- [x] Run the test command before implementation and confirm it fails because the proxy module does not exist.
- [x] Add `weatherProxy.ts`, `package.json`, and `function-config.json`; use `QWEATHER_API_HOST` and `QWEATHER_API_KEY`, place the key in `X-QW-Api-Key`, make current weather required and supplementary endpoints optional.
- [x] Run the cloud proxy unit tests and TypeScript compilation until they pass.

### Task 2: Application Mapping Contract

- [x] Add `QWeatherMapper.test.ets` first, covering current/daily/hourly/minutely/alert/AQI mapping, icon conversion for rain and sun, and missing optional data.
- [x] Register the new test and run entry tests before mapper implementation; confirm failure is caused by the absent mapper.
- [x] Add the typed cloud invocation interface and `QWeatherMapper.ets`; return the existing `WeatherSnapshot` without modifying decision engine APIs.
- [x] Run entry tests until mapper tests pass.

### Task 3: Provider Replacement

- [x] Update weather-service error tests first so cloud/provider transport errors resolve to the existing error state and no longer depend on Weather Service capability availability.
- [x] Replace `WeatherService.ets` with a cloud-object call plus mapper use; delete `WeatherKitBridge.ets` and remove all Weather Service Kit imports.
- [x] Update the failure page text so errors describe data retrieval failures rather than instructing users to enable Weather Service Kit.
- [x] Run the full entry unit-test command.

### Task 4: Build And Deployment Handoff

- [x] Run `hvigorw assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug --no-daemon --no-incremental` from `Application`.
- [x] Search source for `WeatherServiceKit` and credential literals; confirm no client dependency or QWeather key exists in packaged source.
- [x] Give the user DevEco/AGC deployment instructions for `weather-proxy`, including adding `QWEATHER_API_HOST` and the rotated `QWEATHER_API_KEY` to cloud environment configuration.
- [x] After deployment, install/run on the device and validate that current location displays a weather decision backed by live QWeather data.

## Execution Note

This workspace does not currently expose Git repository metadata, so this plan
uses test/build checkpoints rather than commit checkpoints.
