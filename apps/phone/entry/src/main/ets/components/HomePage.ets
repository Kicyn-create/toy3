import {
  KEY_BATTERY, KEY_DAILY_MIN, KEY_INTERACTIONS,
  CardBox, PillLabel, ScreenHeader, SettingSlider, showTip
} from './Common';

@Component
export struct HomePage {
  onSwitchTab?: (index: number) => void;
  @StorageLink(KEY_BATTERY) battery: number = 86;
  @StorageLink(KEY_DAILY_MIN) dailyMin: number = 42;
  @StorageLink(KEY_INTERACTIONS) interactions: number = 18;

  build() {
    Column({ space: 11 }) {
      ScreenHeader({
        title: '福气小羊',
        subtitle: '今天开心心情 · 客厅',
        rightIcon: '📍',
        online: true
      })

      // 玩偶状态卡
      CardBox({ cream: true, pad: 10 }) {
        Row() {
          PillLabel({
            text: '暖暖 · 小羊陪伴玩偶',
            bg: $r('app.color.gold_soft'),
            fg: $r('app.color.gold_text'),
            fontSize: 10
          })
          Text('软总线直连 8ms')
            .fontSize(10)
            .fontColor($r('app.color.gold_text'))
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Image($r('app.media.nuannuan'))
          .width(148)
          .height(148)
          .objectFit(ImageFit.Contain)
          .margin({ top: -6, bottom: -6 })

        Row() {
          PillLabel({
            text: `🔋 电量 ${this.battery}%`,
            bg: $r('app.color.pill_ink_bg'),
            fg: $r('app.color.ink'),
            fontSize: 10
          })
          PillLabel({
            text: '刚刚互动',
            bg: $r('app.color.coral_soft'),
            fg: $r('app.color.coral'),
            fontSize: 10
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }

      // 亮度 / 音量
      CardBox({ pad: 12 }) {
        SettingSlider({ label: '灯光亮度' })
        SettingSlider({ label: '音量', isVolume: true })
      }

      // 快捷操作
      Row({ space: 8 }) {
        Button('📖 请故事')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.ink'))
          .backgroundColor($r('app.color.gold'))
          .layoutWeight(1)
          .height(42)
          .borderRadius(11)
          .onClick(() => {
            this.interactions += 1;
            this.dailyMin += 1;
            showTip('📖 已向暖暖下发《福气小羊》故事');
          })

        Button('远程遥控')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.white'))
          .backgroundColor($r('app.color.coral'))
          .layoutWeight(1)
          .height(42)
          .borderRadius(11)
          .shadow({ radius: 10, color: '#40C9563E', offsetX: 0, offsetY: 4 })
          .onClick(() => {
            if (this.onSwitchTab) {
              this.onSwitchTab(1);
            }
          })
      }
      .width('100%')

      // KPI 三宫格
      Row({ space: 7 }) {
        Column({ space: 2 }) {
          Text(`${this.dailyMin}分钟`)
            .fontSize(18)
            .fontWeight(FontWeight.Bolder)
            .fontColor($r('app.color.green'))
          Text('今日陪伴').fontSize(10).fontColor($r('app.color.muted'))
        }
        .layoutWeight(1)
        .padding({ top: 9, bottom: 9 })
        .backgroundColor($r('app.color.paper'))
        .border({ width: 1, color: $r('app.color.line') })
        .borderRadius(12)

        Column({ space: 2 }) {
          Text(`${this.interactions}次`)
            .fontSize(18)
            .fontWeight(FontWeight.Bolder)
            .fontColor($r('app.color.green'))
          Text('互动次数').fontSize(10).fontColor($r('app.color.muted'))
        }
        .layoutWeight(1)
        .padding({ top: 9, bottom: 9 })
        .backgroundColor($r('app.color.paper'))
        .border({ width: 1, color: $r('app.color.line') })
        .borderRadius(12)

        Column({ space: 2 }) {
          Text('3/5')
            .fontSize(18)
            .fontWeight(FontWeight.Bolder)
            .fontColor($r('app.color.green'))
          Text('任务完成').fontSize(10).fontColor($r('app.color.muted'))
        }
        .layoutWeight(1)
        .padding({ top: 9, bottom: 9 })
        .backgroundColor($r('app.color.paper'))
        .border({ width: 1, color: $r('app.color.line') })
        .borderRadius(12)
      }
      .width('100%')

      // 暖暖留言 + AI 育儿洞察
      CardBox({ pad: 11 }) {
        Column({ space: 6 }) {
          Column({ space: 4 }) {
            Text('暖暖刚刚说　2 分钟前')
              .fontSize(10.5)
              .fontColor($r('app.color.muted'))
            Row({ space: 7 }) {
              Text('▶')
                .fontSize(16)
                .fontColor($r('app.color.coral'))
              Text('“妈妈，晚上能给我讲故事吗？”')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.ink'))
                .layoutWeight(1)
            }
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding(10)
          .backgroundColor($r('app.color.paper'))
          .border({ width: 1, color: $r('app.color.line') })
          .borderRadius(12)

          Column({ space: 3 }) {
            Text('✨ AI 育儿洞察')
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.gold_text'))
            Text('· 暖暖讲了《福气小羊》的故事（16:28）')
              .fontSize(11)
              .fontColor($r('app.color.muted'))
            Text('· 暖暖连续 7 天主动问好（15:50）')
              .fontSize(11)
              .fontColor($r('app.color.muted'))
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
        }
      }
    }
    .width('100%')
  }
}
