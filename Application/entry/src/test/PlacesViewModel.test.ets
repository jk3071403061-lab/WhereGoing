import { describe, it, expect } from '@ohos/hypium';
import { common } from '@kit.AbilityKit';
import { ActivityCategory, DecisionType } from '../main/ets/model/WeatherState';
import { StageFourSelectionContract } from '../main/ets/model/HomeWeatherState';
import { LocationResult } from '../main/ets/model/LocationState';
import {
  NearbyPlace,
  PlaceRouteStatus,
  PlaceSearchErrorType,
  PlaceSearchLoadState,
  PlaceServiceException,
  RouteLoadState,
  WalkingRouteSummary
} from '../main/ets/model/PlaceState';
import {
  PlaceSearchClient,
  WalkingRouteClient,
  PlacesViewModel
} from '../main/ets/viewmodel/PlacesViewModel';

function selection(category: ActivityCategory): StageFourSelectionContract {
  return {
    category,
    activityDisplayName: '躲进书店',
    ctaText: '查看附近书店',
    weatherDecisionType: DecisionType.RAIN,
    weatherHeadline: '雨会在 16:10 后变小',
    restrictOutdoor: true,
    cityName: '深圳',
    updatedAt: '2026-05-31T10:00:00.000Z',
    nextStageHint: '查看附近地点'
  };
}

function location(): LocationResult {
  return {
    latitude: 22.543096,
    longitude: 114.057865,
    accuracy: 800,
    timestamp: 1780212000000
  };
}

function place(id: string, distance: number): NearbyPlace {
  return {
    siteId: id,
    name: `地点 ${id}`,
    address: '深南大道 100 号',
    category: ActivityCategory.BOOKSTORE,
    categoryLabel: '书店',
    poiTypes: ['BOOKSTORE'],
    location: { latitude: 22.54 + distance / 100000, longitude: 114.05 },
    straightDistanceMeters: distance,
    straightDistanceText: `直线距离 ${distance} m`,
    routeStatus: PlaceRouteStatus.LOADING,
    route: null,
    routeErrorType: null,
    routeFallbackText: ''
  };
}

class FakePlaceSearchClient implements PlaceSearchClient {
  places: NearbyPlace[] = [];
  error: PlaceServiceException | null = null;
  lastRadius: number = 0;
  callCount: number = 0;

  async searchNearby(
    _context: common.Context,
    _location: LocationResult,
    _category: ActivityCategory,
    radiusMeters: number,
    _pageSize: number
  ): Promise<NearbyPlace[]> {
    this.callCount++;
    this.lastRadius = radiusMeters;
    if (this.error !== null) {
      throw this.error;
    }
    return this.places;
  }
}

class FakeWalkingRouteClient implements WalkingRouteClient {
  errorBySiteId: Record<string, PlaceServiceException> = {};

  async getWalkingRoute(
    _context: common.Context,
    _origin: LocationResult,
    target: NearbyPlace
  ): Promise<WalkingRouteSummary> {
    const error = this.errorBySiteId[target.siteId];
    if (error !== undefined) {
      throw error;
    }
    return {
      distanceMeters: 600,
      durationSeconds: 540,
      distanceText: '路线 600 m',
      durationText: '步行约 9 分钟',
      polyline: [
        { latitude: 22.543096, longitude: 114.057865 },
        target.location!
      ],
      hasPolyline: true
    };
  }
}

export default function placesViewModelTest() {
  describe('PlacesViewModel', () => {
    it('should_load_places_and_routes_from_selection_contract_and_location', 0, async () => {
      const search = new FakePlaceSearchClient();
      const route = new FakeWalkingRouteClient();
      search.places = [place('a', 300), place('b', 800)];
      const vm = new PlacesViewModel(search, route);
      vm.setContext({} as common.Context);

      await vm.open(selection(ActivityCategory.BOOKSTORE), location());

      expect(vm.loadState).assertEqual(PlaceSearchLoadState.SUCCESS);
      expect(vm.routeState).assertEqual(RouteLoadState.AVAILABLE);
      expect(vm.places.length).assertEqual(2);
      expect(vm.places[0].routeStatus).assertEqual(PlaceRouteStatus.AVAILABLE);
      expect(vm.places[0].route!.durationText).assertEqual('步行约 9 分钟');
      expect(vm.selectedPlaceId).assertEqual('a');
      expect(search.lastRadius).assertEqual(3000);
    });

    it('should_keep_place_list_when_one_route_fails', 0, async () => {
      const search = new FakePlaceSearchClient();
      const route = new FakeWalkingRouteClient();
      search.places = [place('a', 300), place('b', 800)];
      route.errorBySiteId['b'] =
        new PlaceServiceException(PlaceSearchErrorType.ROUTE_UNAVAILABLE, 1002602005, 'route unavailable');
      const vm = new PlacesViewModel(search, route);
      vm.setContext({} as common.Context);

      await vm.open(selection(ActivityCategory.BOOKSTORE), location());

      expect(vm.loadState).assertEqual(PlaceSearchLoadState.SUCCESS);
      expect(vm.routeState).assertEqual(RouteLoadState.PARTIAL);
      expect(vm.places[0].routeStatus).assertEqual(PlaceRouteStatus.AVAILABLE);
      expect(vm.places[1].routeStatus).assertEqual(PlaceRouteStatus.UNAVAILABLE);
      expect(vm.places[1].routeFallbackText).assertEqual('路线暂时算不出来，先看直线距离 800 m');
    });

    it('should_not_call_map_service_when_location_is_missing', 0, async () => {
      const search = new FakePlaceSearchClient();
      const route = new FakeWalkingRouteClient();
      const vm = new PlacesViewModel(search, route);
      vm.setContext({} as common.Context);

      await vm.open(selection(ActivityCategory.BOOKSTORE), null);

      expect(vm.loadState).assertEqual(PlaceSearchLoadState.LOCATION_UNAVAILABLE);
      expect(search.callCount).assertEqual(0);
      expect(vm.error!.type).assertEqual(PlaceSearchErrorType.LOCATION_UNAVAILABLE);
    });

    it('should_show_empty_state_and_allow_expand_radius_retry', 0, async () => {
      const search = new FakePlaceSearchClient();
      const route = new FakeWalkingRouteClient();
      const vm = new PlacesViewModel(search, route);
      vm.setContext({} as common.Context);

      await vm.open(selection(ActivityCategory.BOOKSTORE), location());
      expect(vm.loadState).assertEqual(PlaceSearchLoadState.EMPTY);
      expect(search.lastRadius).assertEqual(3000);

      search.places = [place('c', 1200)];
      await vm.expandRadiusAndRetry();

      expect(vm.loadState).assertEqual(PlaceSearchLoadState.SUCCESS);
      expect(search.lastRadius).assertEqual(5000);
      expect(vm.isExpandedRadius).assertEqual(true);
    });

    it('should_classify_map_service_configuration_errors_as_service_unavailable', 0, async () => {
      const search = new FakePlaceSearchClient();
      const route = new FakeWalkingRouteClient();
      search.error =
        new PlaceServiceException(PlaceSearchErrorType.AUTHENTICATION_FAILED, 1002600003, 'auth failed');
      const vm = new PlacesViewModel(search, route);
      vm.setContext({} as common.Context);

      await vm.open(selection(ActivityCategory.BOOKSTORE), location());

      expect(vm.loadState).assertEqual(PlaceSearchLoadState.SERVICE_UNAVAILABLE);
      expect(vm.error!.type).assertEqual(PlaceSearchErrorType.AUTHENTICATION_FAILED);
    });
  });
}
