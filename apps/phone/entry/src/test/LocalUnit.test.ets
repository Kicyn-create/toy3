import { describe, it, expect } from '@ohos/hypium';
import { DemoDevice, SETUP, stars } from '../main/ets/services/ToyDevice';
import { SETUP_EN } from '../main/ets/services/Labels';

export default function localUnitTest() {
  describe('ToyDevice', () => {
    it('countsEachCompletedHabitOnce', 0, () => {
      const expected: number[] = [0, 1, 1, 2, 1, 2, 2, 3];
      for (let mask = 0; mask < expected.length; mask++) {
        expect(stars(mask)).assertEqual(expected[mask]);
      }
    });

    it('ignoresBitsOutsideTheThreeDailyHabits', 0, () => {
      expect(stars(8)).assertEqual(0);
      expect(stars(13)).assertEqual(2);
    });

    it('labelsSimulatedCommandsAndPreservesZeroVolume', 0, () => {
      const device = new DemoDevice();
      expect(device.command('音量', '0')).assertEqual('模拟 · 音量 0');
    });

    it('reportsUnavailableDeviceServices', 0, () => {
      const device = new DemoDevice();
      expect(device.diagnose()).assertContain('未接入 BLE、MQTT');
    });

    it('keepsDestinationAndPlaybackPositionOnHandoff', 0, () => {
      const device = new DemoDevice();
      expect(device.transfer('儿童手表', '08:35')).assertEqual('模拟接续 · 儿童手表 · 08:35');
    });

    it('providesBothLanguagesForEachSetupStep', 0, () => {
      expect(SETUP.length).assertEqual(5);
      expect(SETUP_EN.length).assertEqual(SETUP.length);
      for (let step = 0; step < SETUP.length; step++) {
        expect(SETUP[step].trim().length > 0).assertTrue();
        expect(SETUP_EN[step].trim().length > 0).assertTrue();
      }
    });
  });
}
