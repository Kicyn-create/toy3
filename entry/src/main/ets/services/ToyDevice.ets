export interface ToyDevice {
  command(action: string, value: string): string
  diagnose(): string
  transfer(to: string, progress: string): string
}
export class DemoDevice implements ToyDevice {
  command(action: string, value: string): string {
    return '模拟 · ' + action + ' ' + value;
  }
  diagnose(): string {
    return '本机演示 · 未接入 BLE、MQTT 或语音服务，固件版本未知';
  }
  transfer(to: string, progress: string): string {
    return '模拟接续 · ' + to + ' · ' + progress;
  }
}
export function dayKey(): string {
  return new Date().toDateString();
}
export function stars(bits: number): number {
  return (bits & 1) + ((bits >> 1) & 1) + ((bits >> 2) & 1);
}
export const SETUP: string[] = [
  '选择小池 AI 机芯（WS63 / HI-AI）。打开电源，等待黄色配网灯亮起。',
  '在微信扫描机芯配套二维码，打开 StarFish 小程序，开启蓝牙并选择对应的 HI-AI 设备。',
  '在小程序选择 2.4 GHz Wi-Fi 并输入密码。紫灯表示失败，请检查网络。换网时长按机芯多功能键约 3 秒。',
  '在 xiaozhi.me 控制台添加设备，输入玩偶播报的 6 位激活码。没听清可单击多功能键重播。',
  '重启后尝试唤醒。绿灯表示聆听，红灯表示回答，单击可打断。离线只能唤醒。请以实际机芯说明为准。'
];
