import { describe, it, expect } from '@ohos/hypium';
import { ActivityCategory } from '../main/ets/model/WeatherState';
import {
  PlaceRouteStatus,
  buildRouteCacheKey,
  formatRouteDistance,
  formatStraightDistance,
  formatWalkingDuration,
  getCafePoiEncodingNote,
  getPoiTypesForActivity,
  documentedCafePoiTypes
} from '../main/ets/model/PlaceState';

export default function placeStateTest() {
  describe('PlaceState', () => {
    it('should_map_every_stable_activity_to_official_poi_types', 0, () => {
      expect(getPoiTypesForActivity(ActivityCategory.BOOKSTORE).join('|')).assertEqual('BOOKSTORE');
      expect(getPoiTypesForActivity(ActivityCategory.CAFE).join('|')).assertEqual('COFFEE_TEA');
      expect(getPoiTypesForActivity(ActivityCategory.CINEMA).join('|')).assertEqual('CINEMA');
      expect(getPoiTypesForActivity(ActivityCategory.MUSEUM).join('|')).assertEqual('MUSEUM|ART_MUSEUM|GALLERY');
      expect(getPoiTypesForActivity(ActivityCategory.PARK).join('|')).assertEqual('PARK');
      expect(getPoiTypesForActivity(ActivityCategory.ATTRACTION).join('|')).assertEqual('TOURIST_ATTRACTION');
      expect(getPoiTypesForActivity(ActivityCategory.SHOPPING_CENTER).join('|')).assertEqual('SHOPPING_CENTER');
      expect(getPoiTypesForActivity(ActivityCategory.LIBRARY).join('|')).assertEqual('LIBRARY');
    });

    it('should_keep_documented_cafe_type_visible_without_using_non_ascii_search_type', 0, () => {
      expect(documentedCafePoiTypes().join('|')).assertEqual('CAFé|COFFEE_TEA');
      expect(getPoiTypesForActivity(ActivityCategory.CAFE).indexOf('CAFé')).assertEqual(-1);
      expect(getCafePoiEncodingNote().indexOf('COFFEE_TEA') >= 0).assertEqual(true);
    });

    it('should_format_straight_distance_and_route_distance_with_different_labels', 0, () => {
      expect(formatStraightDistance(280)).assertEqual('直线距离 280 m');
      expect(formatStraightDistance(1560)).assertEqual('直线距离 1.6 km');
      expect(formatRouteDistance(280)).assertEqual('路线 280 m');
      expect(formatRouteDistance(1560)).assertEqual('路线 1.6 km');
    });

    it('should_format_walking_duration_only_from_route_seconds', 0, () => {
      expect(formatWalkingDuration(60)).assertEqual('步行约 1 分钟');
      expect(formatWalkingDuration(480)).assertEqual('步行约 8 分钟');
      expect(formatWalkingDuration(3900)).assertEqual('步行约 1 小时 5 分钟');
    });

    it('should_build_stable_route_cache_key_from_site_and_coordinates', 0, () => {
      const key: string = buildRouteCacheKey(
        'site-1',
        { latitude: 22.543096, longitude: 114.057865 },
        { latitude: 22.553096, longitude: 114.067865 }
      );
      expect(key).assertEqual('site-1:22.54310,114.05787->22.55310,114.06787');
    });

    it('should_expose_route_status_for_item_level_degradation', 0, () => {
      expect(PlaceRouteStatus.LOADING).assertEqual('loading');
      expect(PlaceRouteStatus.AVAILABLE).assertEqual('available');
      expect(PlaceRouteStatus.UNAVAILABLE).assertEqual('unavailable');
      expect(PlaceRouteStatus.QUOTA_LIMITED).assertEqual('quotaLimited');
    });
  });
}
