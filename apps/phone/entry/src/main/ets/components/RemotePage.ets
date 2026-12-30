import {
  KEY_INTERCOM, KEY_LIGHT, KEY_SYNC_COUNT,
  CardBox, CardTitle, PillLabel, ScreenHeader, SettingSlider, showTip
} from './Common';

interface ActionItem {
  emoji: string;
  label: string;
  bg: ResourceColor;
  tip: string;
}

@Component
export struct RemotePage {
  @StorageLink(KEY_INTERCOM) intercom: boolean = false;
  @StorageLink(KEY_LIGHT) light: number = 60;
  @StorageLink(KEY_SYNC_COUNT) syncCount: number = 0;

  private actions: ActionItem[] = [
    { emoji: '🤗', label: '抱抱', bg: $r('app.color.action_hug'), tip: '🤗 已下发「抱抱」动作' },
    { emoji: '👍', label: '点头', bg: $r('app.color.action_nod'), tip: '👍 已下发「点头」动作' },
    { emoji: '💃', label: '摇摆', bg: $r('app.color.action_sway'), tip: '💃 已下发「摇摆」动作' },
    { emoji: '🎵', label: '哼唱', bg: $r('app.color.action_hum'), tip: '🎵 已下发「哼唱」动作' }
  ];

  build() {
    Column({ space: 11 }) {
      ScreenHeader({
        title: '远程遥控',
        subtitle: '软总线直连 8ms · 今天',
        rightPill: '已连接'
      })

      // 暖暖陪伴卡
      CardBox({ cream: true, pad: 11 }) {
        Column({ space: 2 }) {
          Text('今天想聊点什么？')
            .fontSize(14)
            .fontWeight(FontWeight.Bolder)
            .fontColor($r('app.color.green'))
          Image($r('app.media.nuannuan'))
            .width(136)
            .height(136)
            .objectFit(ImageFit.Contain)
          Text(`暖暖灯光 ${this.light}% · 心情开心`)
            .fontSize(11.5)
            .fontColor($r('app.color.muted'))
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }

      // 亮度 / 音量
      CardBox({ pad: 12 }) {
        SettingSlider({ label: '灯光亮度' })
        SettingSlider({ label: '音量', isVolume: true })
      }

      // 动作控制
      Column({ space: 7 }) {
        CardTitle({ title: '动作控制', rightText: '轻触即达' })
        Row({ space: 6 }) {
          ForEach(this.actions, (item: ActionItem) => {
            Column({ space: 3 }) {
              Text(item.emoji).fontSize(20)
              Text(item.label)
                .fontSize(11)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.ink'))
            }
            .width('100%')
            .padding({ top: 10, bottom: 10 })
            .backgroundColor(item.bg)
            .border({ width: 1, color: $r('app.color.line') })
            .borderRadius(12)
            .onClick(() => {
              this.syncCount += 1;
              showTip(`${item.tip} · 8ms 已同步`);
            })
          }, (item: ActionItem) => item.label)
        }
        .width('100%')
      }
      .width('100%')

      // 对讲 / 停止
      Row({ space: 8 }) {
        Button(this.intercom ? '● 对讲中 · 松开结束' : '◉ 按住对讲')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.white'))
          .backgroundColor(this.intercom ? $r('app.color.coral_deep') : $r('app.color.coral'))
          .layoutWeight(1.5)
          .height(44)
          .borderRadius(11)
          .onTouch((event: TouchEvent) => {
            if (event.type === TouchType.Down) {
              this.intercom = true;
              showTip('对讲通道已建立，暖暖已唤醒');
            } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
              this.intercom = false;
            }
          })

        Button('⏹ 立即停止')
          .fontSize(12.5)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.ink'))
          .backgroundColor($r('app.color.paper'))
          .border({ width: 1, color: '#D9C8B0' })
          .layoutWeight(1)
          .height(44)
          .borderRadius(11)
          .onClick(() => {
            this.intercom = false;
            showTip('⏹ 立即停止已下发，三端已同步');
          })
      }
      .width('100%')

      // 提示
      CardBox({ pad: 10 }) {
        Text('按住对讲时立即唤醒玩具，松开后自动回到待机；可随时用「立即停止」中断当前动作。')
          .fontSize(11)
          .lineHeight(17)
          .fontColor($r('app.color.muted'))
      }
    }
    .width('100%')
  }
}
