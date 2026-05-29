import * as assert from 'assert';
import { test } from 'node:test';
import {
  buildCoordinatePath,
  buildV7Path,
  formatLocation,
  normalizeHost
} from './weatherProxy';

test('formats longitude and latitude to the QWeather coordinate contract', () => {
  assert.strictEqual(formatLocation(31.2345, 121.4789), '121.48,31.23');
});

test('rejects coordinates outside valid ranges', () => {
  assert.throws(() => formatLocation(91, 121.47), /Invalid latitude/);
  assert.throws(() => formatLocation(31.23, -181), /Invalid longitude/);
});

test('builds API paths without exposing credentials in query parameters', () => {
  const nowPath = buildV7Path('/v7/weather/now', 31.2345, 121.4789);
  const warningPath = buildCoordinatePath('/weatheralert/v1/current', 31.2345, 121.4789, true);

  assert.strictEqual(nowPath, '/v7/weather/now?location=121.48,31.23&lang=zh');
  assert.strictEqual(warningPath, '/weatheralert/v1/current/31.23/121.48?localTime=true&lang=zh');
  assert.strictEqual(nowPath.includes('key='), false);
});

test('accepts only a QWeather API hostname without a protocol or path', () => {
  assert.strictEqual(normalizeHost('example.re.qweatherapi.com'), 'example.re.qweatherapi.com');
  assert.throws(() => normalizeHost('https://example.re.qweatherapi.com'), /Invalid QWeather API host/);
  assert.throws(() => normalizeHost('example.invalid.test'), /Invalid QWeather API host/);
});
