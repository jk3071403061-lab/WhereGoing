import { AsyncCallback, BusinessError } from '@kit.BasicServicesKit';
import { MapComponent, map, mapCommon } from '@kit.MapKit';
import { PlaceLatLng } from '../../model/PlaceState';

@ComponentV2
export struct RouteMapPreview {
  @Require @Param polyline: PlaceLatLng[];
  @Require @Param fallbackCenter: PlaceLatLng | null;

  private mapOptions: mapCommon.MapOptions = {
    mapType: mapCommon.MapType.STANDARD,
    position: {
      target: {
        latitude: 0,
        longitude: 0
      },
      zoom: 15
    },
    zoomControlsEnabled: false,
    myLocationControlsEnabled: false,
    scaleControlsEnabled: true,
    rotateGesturesEnabled: false,
    tiltGesturesEnabled: false
  };
  private callback: AsyncCallback<map.MapComponentController> =
    async (_err: BusinessError, controller: map.MapComponentController) => {
      this.mapController = controller;
      await this.drawRoute();
    };
  private mapController: map.MapComponentController | null = null;

  aboutToAppear(): void {
    const center: PlaceLatLng = this.centerPoint();
    this.mapOptions = {
      mapType: mapCommon.MapType.STANDARD,
      position: {
        target: {
          latitude: center.latitude,
          longitude: center.longitude
        },
        zoom: 15
      },
      zoomControlsEnabled: false,
      myLocationControlsEnabled: false,
      scaleControlsEnabled: true,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false
    };
    this.callback = async (_err: BusinessError, controller: map.MapComponentController) => {
      this.mapController = controller;
      await this.drawRoute();
    };
  }

  build() {
    Stack() {
      MapComponent({ mapOptions: this.mapOptions, mapCallback: this.callback })
        .width('100%')
        .height('100%');
    }
    .width('100%')
    .height(190)
    .borderRadius(20)
    .clip(true)
    .backgroundColor('#EAF0EC')
  }

  private async drawRoute(): Promise<void> {
    if (this.mapController === null || this.polyline.length < 2) {
      return;
    }

    const options: mapCommon.MapPolylineOptions = {
      points: this.toMapPoints(this.polyline),
      clickable: false,
      color: 0xFF2F6B5E,
      visible: true,
      width: 10,
      zIndex: 2,
      gradient: false
    };
    try {
      await this.mapController.addPolyline(options);
    } catch (_err) {
      // Route preview is decorative; the list remains usable if the overlay fails.
    }
  }

  private centerPoint(): PlaceLatLng {
    if (this.polyline.length > 0) {
      return this.polyline[Math.floor(this.polyline.length / 2)];
    }
    if (this.fallbackCenter !== null) {
      return this.fallbackCenter;
    }
    return { latitude: 0, longitude: 0 };
  }

  private toMapPoints(points: PlaceLatLng[]): mapCommon.LatLng[] {
    const result: mapCommon.LatLng[] = [];
    for (let i = 0; i < points.length; i++) {
      result.push({
        latitude: points[i].latitude,
        longitude: points[i].longitude
      });
    }
    return result;
  }
}
