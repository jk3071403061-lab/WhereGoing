import { common } from '@kit.AbilityKit';
import { StageFourSelectionContract } from '../model/HomeWeatherState';
import { LocationResult } from '../model/LocationState';
import { ActivityCategory } from '../model/WeatherState';
import {
  DEFAULT_PLACE_SEARCH_PAGE_SIZE,
  DEFAULT_PLACE_SEARCH_RADIUS_METERS,
  EXPANDED_PLACE_SEARCH_RADIUS_METERS,
  NearbyPlace,
  PlaceRouteStatus,
  PlaceSearchError,
  PlaceSearchErrorType,
  PlaceSearchLoadState,
  PlaceServiceException,
  RouteLoadState,
  WalkingRouteSummary,
  formatStraightDistance
} from '../model/PlaceState';
import { PlaceSearchService } from '../service/PlaceSearchService';
import { WalkingRouteService } from '../service/WalkingRouteService';

export interface PlaceSearchClient {
  searchNearby(
    context: common.Context,
    location: LocationResult,
    category: ActivityCategory,
    radiusMeters: number,
    pageSize: number
  ): Promise<NearbyPlace[]>;
}

export interface WalkingRouteClient {
  getWalkingRoute(
    context: common.Context,
    origin: LocationResult,
    target: NearbyPlace
  ): Promise<WalkingRouteSummary>;
}

class DefaultPlaceSearchClient implements PlaceSearchClient {
  async searchNearby(
    context: common.Context,
    location: LocationResult,
    category: ActivityCategory,
    radiusMeters: number,
    pageSize: number
  ): Promise<NearbyPlace[]> {
    return PlaceSearchService.searchNearby(context, location, category, radiusMeters, pageSize);
  }
}

class DefaultWalkingRouteClient implements WalkingRouteClient {
  async getWalkingRoute(
    context: common.Context,
    origin: LocationResult,
    target: NearbyPlace
  ): Promise<WalkingRouteSummary> {
    return WalkingRouteService.getWalkingRoute(context, origin, target);
  }
}

@ObservedV2
export class PlacesViewModel {
  @Trace loadState: PlaceSearchLoadState = PlaceSearchLoadState.IDLE;
  @Trace routeState: RouteLoadState = RouteLoadState.IDLE;
  @Trace places: NearbyPlace[] = [];
  @Trace selectedPlaceId: string = '';
  @Trace radiusMeters: number = DEFAULT_PLACE_SEARCH_RADIUS_METERS;
  @Trace isExpandedRadius: boolean = false;
  @Trace selection: StageFourSelectionContract | null = null;
  @Trace location: LocationResult | null = null;
  @Trace error: PlaceSearchError | null = null;
  @Trace routeNotice: string = '';

  private context: common.Context | null = null;
  private searchClient: PlaceSearchClient;
  private routeClient: WalkingRouteClient;
  private loading: boolean = false;

  constructor(searchClient?: PlaceSearchClient, routeClient?: WalkingRouteClient) {
    this.searchClient = searchClient === undefined ? new DefaultPlaceSearchClient() : searchClient;
    this.routeClient = routeClient === undefined ? new DefaultWalkingRouteClient() : routeClient;
  }

  setContext(context: common.Context): void {
    this.context = context;
  }

  async open(selection: StageFourSelectionContract | null, location: LocationResult | null): Promise<void> {
    this.selection = selection;
    this.location = location;
    this.radiusMeters = DEFAULT_PLACE_SEARCH_RADIUS_METERS;
    this.isExpandedRadius = false;
    await this.searchCurrentRadius();
  }

  async retry(): Promise<void> {
    await this.searchCurrentRadius();
  }

  async expandRadiusAndRetry(): Promise<void> {
    this.radiusMeters = EXPANDED_PLACE_SEARCH_RADIUS_METERS;
    this.isExpandedRadius = true;
    await this.searchCurrentRadius();
  }

  selectPlace(siteId: string): void {
    this.selectedPlaceId = siteId;
  }

  private async searchCurrentRadius(): Promise<void> {
    if (this.loading) {
      return;
    }

    if (this.selection === null) {
      this.applyPageError(PlaceSearchLoadState.ERROR, {
        type: PlaceSearchErrorType.PARAMETER_ERROR,
        code: -1,
        message: '活动选择已失效，请返回首页重新选择。'
      });
      return;
    }

    if (this.location === null) {
      this.applyPageError(PlaceSearchLoadState.LOCATION_UNAVAILABLE, {
        type: PlaceSearchErrorType.LOCATION_UNAVAILABLE,
        code: -1,
        message: '需要当前位置才能找附近地点。'
      });
      return;
    }

    if (this.context === null) {
      this.applyPageError(PlaceSearchLoadState.SERVICE_UNAVAILABLE, {
        type: PlaceSearchErrorType.SERVICE_UNAVAILABLE,
        code: -1,
        message: '地点服务暂不可用。'
      });
      return;
    }

    this.loading = true;
    this.loadState = PlaceSearchLoadState.LOADING;
    this.routeState = RouteLoadState.IDLE;
    this.error = null;
    this.routeNotice = '';
    this.places = [];
    this.selectedPlaceId = '';

    try {
      const places: NearbyPlace[] = await this.searchClient.searchNearby(
        this.context,
        this.location,
        this.selection.category,
        this.radiusMeters,
        DEFAULT_PLACE_SEARCH_PAGE_SIZE
      );
      if (places.length === 0) {
        this.loadState = PlaceSearchLoadState.EMPTY;
        this.routeState = RouteLoadState.IDLE;
        this.error = {
          type: PlaceSearchErrorType.ZERO_RESULT,
          code: 1002603001,
          message: `附近暂时没找到合适的${this.selection.activityDisplayName}`
        };
        return;
      }

      this.places = places;
      this.selectedPlaceId = places[0].siteId;
      await this.loadRoutes();
      this.loadState = PlaceSearchLoadState.SUCCESS;
    } catch (err) {
      this.applySearchException(err);
    } finally {
      this.loading = false;
    }
  }

  private async loadRoutes(): Promise<void> {
    if (this.context === null || this.location === null) {
      return;
    }

    this.routeState = RouteLoadState.LOADING;
    let availableCount: number = 0;
    let unavailableCount: number = 0;
    const routed: NearbyPlace[] = [];

    for (let i = 0; i < this.places.length; i++) {
      const current: NearbyPlace = this.places[i];
      if (current.location === null) {
        routed.push(this.withRouteUnavailable(current, PlaceSearchErrorType.ROUTE_UNAVAILABLE));
        unavailableCount++;
        this.places = routed.concat(this.remainingPlaces(i + 1));
        continue;
      }

      try {
        const route: WalkingRouteSummary = await this.routeClient.getWalkingRoute(this.context, this.location, current);
        routed.push(this.withRouteAvailable(current, route));
        availableCount++;
      } catch (err) {
        const type: PlaceSearchErrorType = this.routeErrorType(err);
        routed.push(this.withRouteUnavailable(current, type));
        unavailableCount++;
      }
      this.places = routed.concat(this.remainingPlaces(i + 1));
    }

    if (availableCount === 0) {
      this.routeState = RouteLoadState.UNAVAILABLE;
      this.routeNotice = '路线暂时算不出来，先看看地点。';
    } else if (unavailableCount > 0) {
      this.routeState = RouteLoadState.PARTIAL;
      this.routeNotice = '部分路线暂时算不出来，地点列表仍可使用。';
    } else {
      this.routeState = RouteLoadState.AVAILABLE;
      this.routeNotice = '';
    }
  }

  private remainingPlaces(startIndex: number): NearbyPlace[] {
    const result: NearbyPlace[] = [];
    for (let i = startIndex; i < this.places.length; i++) {
      result.push(this.places[i]);
    }
    return result;
  }

  private withRouteAvailable(place: NearbyPlace, route: WalkingRouteSummary): NearbyPlace {
    return {
      siteId: place.siteId,
      name: place.name,
      address: place.address,
      category: place.category,
      categoryLabel: place.categoryLabel,
      poiTypes: place.poiTypes,
      location: place.location,
      straightDistanceMeters: place.straightDistanceMeters,
      straightDistanceText: place.straightDistanceText,
      routeStatus: PlaceRouteStatus.AVAILABLE,
      route,
      routeErrorType: null,
      routeFallbackText: ''
    };
  }

  private withRouteUnavailable(place: NearbyPlace, type: PlaceSearchErrorType): NearbyPlace {
    return {
      siteId: place.siteId,
      name: place.name,
      address: place.address,
      category: place.category,
      categoryLabel: place.categoryLabel,
      poiTypes: place.poiTypes,
      location: place.location,
      straightDistanceMeters: place.straightDistanceMeters,
      straightDistanceText: place.straightDistanceText,
      routeStatus: type === PlaceSearchErrorType.ROUTE_QUOTA_EXCEEDED ?
        PlaceRouteStatus.QUOTA_LIMITED : PlaceRouteStatus.UNAVAILABLE,
      route: null,
      routeErrorType: type,
      routeFallbackText: this.routeFallbackText(place, type)
    };
  }

  private routeFallbackText(place: NearbyPlace, type: PlaceSearchErrorType): string {
    if (type === PlaceSearchErrorType.ROUTE_QUOTA_EXCEEDED) {
      return `路线服务繁忙，先看${formatStraightDistance(place.straightDistanceMeters)}`;
    }
    if (type === PlaceSearchErrorType.ROUTE_SAME_ROAD_POINT) {
      return '就在附近，路线暂时算不出来';
    }
    return `路线暂时算不出来，先看${formatStraightDistance(place.straightDistanceMeters)}`;
  }

  private routeErrorType(err: Error): PlaceSearchErrorType {
    if (err instanceof PlaceServiceException) {
      return err.errorType;
    }
    return PlaceSearchErrorType.ROUTE_UNAVAILABLE;
  }

  private applySearchException(err: Error): void {
    if (err instanceof PlaceServiceException) {
      const placeError: PlaceSearchError = {
        type: err.errorType,
        code: err.errorCode,
        message: err.message
      };
      if (err.errorType === PlaceSearchErrorType.ZERO_RESULT) {
        this.applyPageError(PlaceSearchLoadState.EMPTY, placeError);
      } else if (err.errorType === PlaceSearchErrorType.AUTHENTICATION_FAILED ||
        err.errorType === PlaceSearchErrorType.SERVICE_UNAVAILABLE ||
        err.errorType === PlaceSearchErrorType.QUOTA_EXCEEDED) {
        this.applyPageError(PlaceSearchLoadState.SERVICE_UNAVAILABLE, placeError);
      } else {
        this.applyPageError(PlaceSearchLoadState.ERROR, placeError);
      }
      return;
    }

    this.applyPageError(PlaceSearchLoadState.ERROR, {
      type: PlaceSearchErrorType.UNKNOWN,
      code: -1,
      message: '地点查询失败，请稍后重试。'
    });
  }

  private applyPageError(loadState: PlaceSearchLoadState, error: PlaceSearchError): void {
    this.loadState = loadState;
    this.routeState = RouteLoadState.IDLE;
    this.error = error;
    this.places = [];
    this.selectedPlaceId = '';
    this.routeNotice = '';
  }
}
