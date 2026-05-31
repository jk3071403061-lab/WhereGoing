import { describe, it, expect } from '@ohos/hypium';
import { BusinessError } from '@kit.BasicServicesKit';
import {
  PlaceSearchErrorType,
  RawRouteLike,
  RawRouteResultLike
} from '../main/ets/model/PlaceState';
import { WalkingRouteService } from '../main/ets/service/WalkingRouteService';

export default function walkingRouteServiceTest() {
  describe('WalkingRouteService', () => {
    it('should_normalize_first_route_using_overview_polyline_and_step_totals', 0, () => {
      const result: RawRouteResultLike = {
        routes: [{
          overviewPolyline: [
            { latitude: 22.5431, longitude: 114.0579 },
            { latitude: 22.5441, longitude: 114.0589 }
          ],
          steps: [
            { distance: 320, duration: 420, roads: [] },
            { distance: 180, duration: 180, roads: [] }
          ]
        }]
      };

      const summary = WalkingRouteService.normalizeRouteResult(result);

      expect(summary === null).assertEqual(false);
      expect(summary!.distanceMeters).assertEqual(500);
      expect(summary!.durationSeconds).assertEqual(600);
      expect(summary!.distanceText).assertEqual('路线 500 m');
      expect(summary!.durationText).assertEqual('步行约 10 分钟');
      expect(summary!.polyline.length).assertEqual(2);
      expect(summary!.hasPolyline).assertEqual(true);
    });

    it('should_merge_road_polylines_when_overview_polyline_is_missing', 0, () => {
      const route: RawRouteLike = {
        steps: [{
          roads: [
            {
              distance: 100,
              duration: 120,
              polyline: [
                { latitude: 22.1, longitude: 114.1 },
                { latitude: 22.2, longitude: 114.2 }
              ]
            },
            {
              distance: 200,
              duration: 300,
              polyline: [
                { latitude: 22.2, longitude: 114.2 },
                { latitude: 22.3, longitude: 114.3 }
              ]
            }
          ]
        }]
      };

      const summary = WalkingRouteService.normalizeRoute(route);

      expect(summary === null).assertEqual(false);
      expect(summary!.distanceMeters).assertEqual(300);
      expect(summary!.durationSeconds).assertEqual(420);
      expect(summary!.polyline.length).assertEqual(3);
      expect(summary!.polyline[1].latitude).assertEqual(22.2);
    });

    it('should_return_null_when_route_has_no_distance_or_duration', 0, () => {
      const summary = WalkingRouteService.normalizeRoute({ steps: [{ roads: [] }] });
      expect(summary === null).assertEqual(true);
    });

    it('should_classify_route_errors_without_escalating_all_item_failures_to_page_failure', 0, () => {
      expect(WalkingRouteService.classifyError({ code: 401, name: '', message: 'Invalid' }).type)
        .assertEqual(PlaceSearchErrorType.PARAMETER_ERROR);
      expect(WalkingRouteService.classifyError({ code: 1002600003, name: '', message: 'Auth failed' }).type)
        .assertEqual(PlaceSearchErrorType.AUTHENTICATION_FAILED);
      expect(WalkingRouteService.classifyError({ code: 1002600006, name: '', message: 'Quota' }).type)
        .assertEqual(PlaceSearchErrorType.ROUTE_QUOTA_EXCEEDED);
      expect(WalkingRouteService.classifyError({ code: 1002600007, name: '', message: 'QPS' }).type)
        .assertEqual(PlaceSearchErrorType.ROUTE_QUOTA_EXCEEDED);
      expect(WalkingRouteService.classifyError({ code: 1002602002, name: '', message: 'Cross region' }).type)
        .assertEqual(PlaceSearchErrorType.ROUTE_UNAVAILABLE);
      expect(WalkingRouteService.classifyError({ code: 1002602006, name: '', message: 'Same road point' }).type)
        .assertEqual(PlaceSearchErrorType.ROUTE_SAME_ROAD_POINT);
    });

    it('should_preserve_route_error_code_in_exception', 0, () => {
      const err: BusinessError = { code: 1002602005, name: '', message: 'Not navigable' };
      const exception = WalkingRouteService.toException(err);
      expect(exception.errorType).assertEqual(PlaceSearchErrorType.ROUTE_UNAVAILABLE);
      expect(exception.errorCode).assertEqual(1002602005);
    });
  });
}
