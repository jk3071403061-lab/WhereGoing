import { describe, it, expect } from '@ohos/hypium';
import { BusinessError } from '@kit.BasicServicesKit';
import { ActivityCategory } from '../main/ets/model/WeatherState';
import {
  PlaceSearchErrorType,
  PlaceRouteStatus,
  RawSiteLike
} from '../main/ets/model/PlaceState';
import { PlaceSearchService } from '../main/ets/service/PlaceSearchService';

export default function placeSearchServiceTest() {
  describe('PlaceSearchService', () => {
    it('should_classify_nearby_search_errors_for_user_facing_states', 0, () => {
      expect(PlaceSearchService.classifyError({ code: 401, name: '', message: 'Invalid' }).type)
        .assertEqual(PlaceSearchErrorType.PARAMETER_ERROR);
      expect(PlaceSearchService.classifyError({ code: 1002600003, name: '', message: 'Auth failed' }).type)
        .assertEqual(PlaceSearchErrorType.AUTHENTICATION_FAILED);
      expect(PlaceSearchService.classifyError({ code: 1002600004, name: '', message: 'Permission disabled' }).type)
        .assertEqual(PlaceSearchErrorType.SERVICE_UNAVAILABLE);
      expect(PlaceSearchService.classifyError({ code: 1002603001, name: '', message: 'Zero result' }).type)
        .assertEqual(PlaceSearchErrorType.ZERO_RESULT);
      expect(PlaceSearchService.classifyError({ code: 1002600002, name: '', message: 'Network' }).type)
        .assertEqual(PlaceSearchErrorType.NETWORK_ERROR);
    });

    it('should_normalize_site_with_name_address_location_and_straight_distance', 0, () => {
      const site: RawSiteLike = {
        siteId: 'book-1',
        name: '中心书店',
        formatAddress: '深南大道 100 号',
        location: { latitude: 22.5431, longitude: 114.0579 },
        distance: 280,
        poi: { poiTypes: ['BOOKSTORE'] }
      };

      const place = PlaceSearchService.normalizeSite(site, ActivityCategory.BOOKSTORE);

      expect(place.siteId).assertEqual('book-1');
      expect(place.name).assertEqual('中心书店');
      expect(place.address).assertEqual('深南大道 100 号');
      expect(place.categoryLabel).assertEqual('书店');
      expect(place.straightDistanceText).assertEqual('直线距离 280 m');
      expect(place.routeStatus).assertEqual(PlaceRouteStatus.LOADING);
      expect(place.location!.latitude).assertEqual(22.5431);
    });

    it('should_apply_consistent_fallbacks_for_missing_optional_site_fields', 0, () => {
      const site: RawSiteLike = {
        siteId: 'unknown-1',
        addressComponent: { city: '深圳市', district: '南山区', street: '科技南路' }
      };

      const place = PlaceSearchService.normalizeSite(site, ActivityCategory.CAFE);

      expect(place.name).assertEqual('未命名地点');
      expect(place.address).assertEqual('深圳市 南山区 科技南路');
      expect(place.straightDistanceText).assertEqual('直线距离暂缺');
      expect(place.location === null).assertEqual(true);
    });

    it('should_sort_and_dedupe_sites_by_site_id_then_distance', 0, () => {
      const sites: RawSiteLike[] = [
        { siteId: 'b', name: '远处书店', distance: 1200 },
        { siteId: 'a', name: '近处书店', distance: 300 },
        { siteId: 'a', name: '重复书店', distance: 100 }
      ];

      const places = PlaceSearchService.normalizeSites(sites, ActivityCategory.BOOKSTORE);

      expect(places.length).assertEqual(2);
      expect(places[0].siteId).assertEqual('a');
      expect(places[0].name).assertEqual('近处书店');
      expect(places[1].siteId).assertEqual('b');
    });

    it('should_preserve_business_error_code_in_exception', 0, () => {
      const err: BusinessError = { code: 1002600004, name: '', message: 'Map permission is not enabled' };
      const exception = PlaceSearchService.toException(err);
      expect(exception.errorType).assertEqual(PlaceSearchErrorType.SERVICE_UNAVAILABLE);
      expect(exception.errorCode).assertEqual(1002600004);
    });
  });
}
