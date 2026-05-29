import { abilityAccessCtrl, Permissions, PermissionRequestResult, common } from '@kit.AbilityKit';
import { PageState, LocationResult, LocationError, LocationErrorType } from '../model/LocationState';
import { LocationService } from '../service/LocationService';

/** 阶段一需要申请的权限 */
const REQUIRED_PERMISSIONS: Array<Permissions> = ['ohos.permission.APPROXIMATELY_LOCATION'];

/**
 * 定位视图模型 —— 管理入口页所有状态与转换。
 * 页面通过绑定 V2 @Local 驱动 UI 刷新。
 */
@ObservedV2
export class LocationViewModel {
  @Trace pageState: PageState = PageState.GUIDE;
  @Trace location: LocationResult | null = null;
  @Trace error: LocationError | null = null;

  /** 定位成功回调 —— 阶段二天气触发点，不改变权限策略 */
  onLocationReady: ((location: LocationResult) => void) | null = null;

  private context: common.UIAbilityContext | null = null;

  /** 页面初始化后注入 Context（用于权限请求） */
  setContext(ctx: common.UIAbilityContext): void {
    this.context = ctx;
  }

  /** 从引导页发起：检查权限 → 未授权则请求 → 已授权则直接定位 */
  async requestPermission(): Promise<void> {
    if (!this.context) {
      return;
    }
    this.pageState = PageState.REQUESTING_PERMISSION;

    const atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    const tokenId: number = this.context.applicationInfo.accessTokenId;

    // 先检查是否已授权
    let grantStatus: abilityAccessCtrl.GrantStatus = abilityAccessCtrl.GrantStatus.PERMISSION_DENIED;
    try {
      grantStatus = await atManager.checkAccessToken(tokenId, REQUIRED_PERMISSIONS[0]);
    } catch (e) {
      // 检查失败，继续走申请流程
    }

    if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
      // 已有授权，直接进入定位
      await this.startLocating();
      return;
    }

    // 未授权 → 拉起系统权限弹窗
    try {
      const result: PermissionRequestResult = await atManager.requestPermissionsFromUser(
        this.context, REQUIRED_PERMISSIONS
      );
      if (result.authResults[0] === 0) {
        // 用户同意
        await this.startLocating();
      } else {
        // 用户拒绝
        this.pageState = PageState.PERMISSION_DENIED;
        this.error = {
          type: LocationErrorType.PERMISSION_DENIED,
          code: -1,
          message: 'User denied location permission'
        };
      }
    } catch (e) {
      // 权限请求本身异常
      this.pageState = PageState.PERMISSION_DENIED;
      this.error = {
        type: LocationErrorType.PERMISSION_DENIED,
        code: -1,
        message: 'Permission request failed'
      };
    }
  }

  /** 执行单次定位 */
  private async startLocating(): Promise<void> {
    this.pageState = PageState.LOCATING;

    // 先检查位置开关
    if (!LocationService.isLocationEnabled()) {
      this.pageState = PageState.LOCATION_UNAVAILABLE;
      this.error = {
        type: LocationErrorType.LOCATION_SWITCH_OFF,
        code: -1,
        message: 'Location switch is off'
      };
      return;
    }

    try {
      const result: LocationResult = await LocationService.getCurrentLocation();
      this.location = result;
      this.error = null;
      this.pageState = PageState.READY;
      if (this.onLocationReady) {
        this.onLocationReady(result);
      }
    } catch (e) {
      const locErr: LocationError = e as LocationError;
      // D2: 权限被撤销后定位返回权限错误 → 回到重新授权态
      if (locErr.type === LocationErrorType.PERMISSION_DENIED) {
        this.pageState = PageState.PERMISSION_DENIED;
      } else if (locErr.type === LocationErrorType.LOCATION_SWITCH_OFF ||
                 locErr.type === LocationErrorType.SERVICE_UNAVAILABLE) {
        this.pageState = PageState.LOCATION_UNAVAILABLE;
      } else {
        this.pageState = PageState.LOCATION_ERROR;
      }
      this.error = locErr;
    }
  }

  /** 从失败/拒绝态重试：权限拒绝态走重新授权，其他直接定位 */
  async retry(): Promise<void> {
    if (this.pageState === PageState.PERMISSION_DENIED) {
      await this.requestPermission();
    } else {
      await this.startLocating();
    }
  }

  /** 从成功交接态重新定位 */
  async relocate(): Promise<void> {
    await this.startLocating();
  }
}
