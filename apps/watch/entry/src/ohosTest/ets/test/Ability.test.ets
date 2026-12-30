import { bundleManager } from '@kit.AbilityKit';
import { describe, it, expect } from '@ohos/hypium';

export default function abilityTest() {
  describe('InstalledToyApp', () => {
    it('matchesBundleAndDevice', 0, () => {
      const info = bundleManager.getBundleInfoForSelfSync(
        bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_HAP_MODULE);
      expect(info.name).assertEqual('com.toy3.watch');
      const entry = info.hapModulesInfo.find(moduleInfo => moduleInfo.name === 'entry');
      expect(entry?.deviceTypes.includes('wearable')).assertTrue();
    });

    it('declaresMicrophoneForVoiceNotes', 0, () => {
      const info = bundleManager.getBundleInfoForSelfSync(
        bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_REQUESTED_PERMISSION);
      expect(info.reqPermissionDetails.some(permission => permission.name === 'ohos.permission.MICROPHONE')).assertTrue();
    });
  });
}
