import {
  KEY_AUTHORITY, KEY_BATTERY, KEY_POLICY_VERSION, KEY_SYNC_COUNT, KEY_VOLUME,
  CardBox, CardTitle, ListLine, PillLabel, ScreenHeader, showTip
} from './Common';

interface DeviceNode {
  icon: string;
  name: string;
  desc: string;
  authority: boolean;
}

@Component
export struct SyncPage {
  @StorageLink(KEY_BATTERY) battery: number = 86;
  @StorageLink(KEY_AUTHORITY) authority: string = 'PC 管理端';
  @StorageLink(KEY_POLICY_VERSION) policyVersion: number = 12;
  @StorageLink(KEY_SYNC_COUNT) syncCount: number = 0;
  @StorageLink(KEY_VOLUME) volume: number = 60;

  private nodes(): DeviceNode[] {
    return [
      { icon: '💻', name: '鸿蒙 PC', desc: '管理权威端', authority: true },
      { icon: '📱', name: '家长手机', desc: '本机 · 看护端', authority: false },
      { icon: '⌚', name: '孩子手表', desc: 'Wi-Fi · 在线', authority: false },
      { icon: '🐑', name: '暖暖玩偶', desc: `🔋 ${this.battery}%`, authority: false }
    ];
  }

  build() {
    Column({ space: 11 }) {
      ScreenHeader({
        title: '超级终端与协同',
        subtitle: '软总线 8ms · 会话 toy-nuan-1001',
        rightPill: '已组网'
      })

      // 附近协同设备
      CardBox({ cream: true, pad: 12 }) {
        Row() {
          Text('附近协同设备')
            .fontSize(14)
            .fontWeight(FontWeight.Bolder)
            .fontColor($r('app.color.ink'))
          PillLabel({
            text: '4 / 4 在线',
            bg: $r('app.color.green_soft'),
            fg: $r('app.color.green_2'),
            fontSize: 10
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 9 })

        Row({ space: 7 }) {
          Column({ space: 5 }) {
            ForEach(this.nodes().slice(0, 2), (node: DeviceNode) => {
              this.NodeCard(node)
            }, (node: DeviceNode) => node.name)
          }
          .layoutWeight(1)

          Column({ space: 5 }) {
            ForEach(this.nodes().slice(2, 4), (node: DeviceNode) => {
              this.NodeCard(node)
            }, (node: DeviceNode) => node.name)
          }
          .layoutWeight(1)
        }
        .width('100%')

        Button('⇄ 将看护会话流转至 PC')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.white'))
          .backgroundColor($r('app.color.coral'))
          .width('100%')
          .height(42)
          .borderRadius(11)
          .margin({ top: 10 })
          .shadow({ radius: 10, color: '#40C9563E', offsetX: 0, offsetY: 4 })
          .onClick(() => {
            const next: string = this.authority === 'PC 管理端' ? '家长手机' : 'PC 管理端';
            this.authority = next;
            this.policyVersion += 1;
            this.syncCount += 1;
            showTip(`看护会话已流转至 ${next} · DDO 已同步`);
          })
      }

      // 分布式数据状态
      CardBox({ pad: 12 }) {
        CardTitle({ title: '分布式数据状态' })
        ListLine({ left: '当前权威端', right: this.authority, rightBold: true })
        ListLine({ left: '策略版本', right: `v${this.policyVersion}`, rightBold: true })
        ListLine({
          left: '同步变更',
          right: `${this.syncCount} 次 · 0 冲突`,
          rightBold: true,
          last: true
        })
      }

      // 权限速览
      CardBox({ pad: 12 }) {
        CardTitle({ title: '权限速览' })
        ListLine({
          left: '💻 PC (L3)',
          rightPill: '策略裁决',
          rightPillBg: $r('app.color.green_soft'),
          rightPillFg: $r('app.color.green_2')
        })
        ListLine({
          left: '📱 家长 (L2)',
          rightPill: '即时控制',
          rightPillBg: $r('app.color.gold_soft'),
          rightPillFg: $r('app.color.gold_text')
        })
        ListLine({
          left: '⌚ 孩子 (L1)',
          rightPill: '白名单内',
          rightPillBg: $r('app.color.pill_ink_bg'),
          rightPillFg: $r('app.color.ink'),
          last: true
        })
      }

      CardBox({ pad: 10 }) {
        Text(`最近同步：DDO playback.volume → ${this.volume}%`)
          .fontSize(11)
          .fontColor($r('app.color.muted'))
      }
    }
    .width('100%')
  }

  @Builder
  NodeCard(node: DeviceNode) {
    Column({ space: 2 }) {
      Row({ space: 4 }) {
        Text(node.icon).fontSize(13)
        Text(node.name)
          .fontSize(11.5)
          .fontWeight(node.authority ? FontWeight.Bolder : FontWeight.Medium)
          .fontColor(node.authority ? $r('app.color.green') : $r('app.color.ink'))
      }
      Text(node.desc)
        .fontSize(10)
        .fontColor($r('app.color.muted'))
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 9, right: 9, top: 8, bottom: 8 })
    .backgroundColor(node.authority ? $r('app.color.green_soft') : $r('app.color.node_bg'))
    .border({ width: 1, color: node.authority ? '#C7DCCE' : $r('app.color.line') })
    .borderRadius(10)
  }
}
