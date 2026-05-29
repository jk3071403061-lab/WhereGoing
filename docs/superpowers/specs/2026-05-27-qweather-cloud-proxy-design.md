# QWeather Cloud Proxy Design

## Context

The application currently requests weather data through HarmonyOS Weather
Service Kit. That Kit is not available to this application class, so the
existing guarded implementation can build and launch but cannot supply real
weather data. The application already has a provider-independent
`WeatherSnapshot` model and an AGC CloudProgram/cloud object channel.

## Decision

Replace Weather Service Kit with a QWeather-backed AGC cloud object named
`weather-proxy`.

- The application sends only latitude and longitude to the cloud object.
- The cloud object reads `QWEATHER_API_HOST` and `QWEATHER_API_KEY` from its
  server-side environment configuration.
- The API key is sent upstream using the `X-QW-Api-Key` request header and is
  never stored in the ArkTS application or packaged HAP.
- QWeather API responses are returned through a typed `cloud_objects`
  interface and mapped in the entry module into the existing
  `WeatherSnapshot` contract.

## Requested Data

The cloud function requests:

- Required: `/v7/weather/now`.
- Optional: `/v7/weather/24h`, `/v7/weather/3d`, `/v7/minutely/5m`,
  `/weatheralert/v1/current/{latitude}/{longitude}`,
  `/airquality/v1/current/{latitude}/{longitude}`, and GeoAPI city lookup.

Failure of an optional request yields missing optional snapshot data rather
than failing the whole weather page. Failure of the current-weather request
causes an application error state.

## Mapping

- QWeather icon codes are converted to the existing decision engine condition
  groups: sunny, cloudy/overcast, rain, snow/ice, fog, haze, dust, hot, cold,
  or unknown.
- The current snapshot uses today's daily `uvIndex`, because the current
  weather endpoint does not return UV index.
- The current snapshot uses the local air quality index level when present.
- Alert color/severity and event code are converted into the existing alert
  shape.
- If GeoAPI is not available, `cityName` remains absent.

## Failure And Security Behavior

- Invalid coordinates are rejected before upstream calls.
- Missing or invalid cloud environment configuration fails without exposing
  credentials in logs or responses.
- Client UI no longer reports that Huawei Weather capability must be enabled;
  provider/cloud/network failures are reported as an unavailable weather
  service.
- The API key previously shared in the conversation must be rotated before
  deployment and only the replacement key may be stored in cloud
  configuration.

## Verification

- Node tests validate cloud proxy location/path construction and optional
  fallback behavior where feasible without live secrets.
- Hypium tests validate QWeather-to-`WeatherSnapshot` mapping and provider
  error classification.
- The entry module must build and its unit tests must pass without importing
  Weather Service Kit.
- Once the user deploys the cloud object and enters environment values, a
  device launch will validate real data loading.
