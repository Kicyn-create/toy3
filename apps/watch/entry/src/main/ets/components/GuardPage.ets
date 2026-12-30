import {
  KEY_BATTERY, CardBox, CardTitle, ListLine, ScreenHeader, showTip
} from './Common';

@Component
export struct GuardPage {
  @StorageLink(KEY_BATTERY) battery: number = 86;

  build() {
    Column({ space: 11 }) {
      ScreenHeader({
        title: '守护中心',
        subtitle: '规则透明 · 孩子安心',
        rightIcon: '⚙'
      })

      // 设备概览
      CardBox({ pad: 11 }) {
        Row({ space: 9 }) {
          Image($r('app.media.nuannuan'))
            .width(48)
            .height(48)
            .objectFit(ImageFit.Contain)
          Column({ space: 2 }) {
            Text('福气 · 暖暖')
              .fontSize(13.5)
              .fontWeight(FontWeight.Bolder)
              .fontColor($r('app.color.ink'))
            Text(`🔋 ${this.battery}% · 软总线 Wi-Fi`)
              .fontSize(11)
              .fontColor($r('app.color.muted'))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('›').fontSize(20).fontColor($r('app.color.muted'))
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .onClick(() => showTip('福气 · 暖暖：在线 · 软总线 Wi-Fi'))
      }

      // 我的智能设备
      CardBox({ pad: 12 }) {
        CardTitle({ title: '我的智能设备' })
        ListLine({
          emoji: '📱',
          left: '设备绑定',
          right: '›',
          onClickAction: () => showTip('设备绑定：已绑定 4 台设备')
        })
        ListLine({
          emoji: '⬡',
          left: '多中心 · 4 台设备',
          right: '›',
          onClickAction: () => showTip('超级终端：4 台设备已组网')
        })
        ListLine({
          emoji: '✦',
          left: '成长中心',
          right: '›',
          onClickAction: () => showTip('成长中心：连续打卡 7 天')
        })
        ListLine({
          emoji: '🛡',
          left: '电子围栏',
          right: '›',
          last: true,
          onClickAction: () => showTip('电子围栏：家 · 中庭 300 米')
        })
      }

      // 分时守护
      CardBox({ pad: 12 }) {
        CardTitle({
          title: '分时守护',
          rightPill: '已按 3 项规则守护',
          rightPillBg: $r('app.color.gold_soft'),
          rightPillFg: $r('app.color.gold_text')
        })
        ListLine({ emoji: '🔒', left: '安全区', right: '家 · 中庭 300 米' })
        ListLine({ emoji: '⏰', left: '防护时段', right: '周五 / 周六 21:30' })
        ListLine({ emoji: '⌛', left: '每日时长', right: '晚间 45 分 · 午休 30 分' })
        ListLine({ emoji: '🌙', left: '睡前时段', right: '21:00 – 07:00', last: true })
      }

      // 最近守护动态
      CardBox({ pad: 11 }) {
        Column({ space: 5 }) {
          Text('最近守护动态')
            .fontSize(14)
            .fontWeight(FontWeight.Bolder)
            .fontColor($r('app.color.ink'))
          Text('16:30　安全区守护已开启 · 法官/家长')
            .fontSize(11)
            .fontColor($r('app.color.muted'))
          Text('07:30　分时守护规则已同步 · 手机/PC·已同步')
            .fontSize(11)
            .fontColor($r('app.color.muted'))
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
      }

      // 隐私承诺
      Column() {
        Text('仅用于守护儿童安全的 SOS 上报，本产品的隐私承诺不收集录音')
          .fontSize(11)
          .lineHeight(16)
          .fontColor($r('app.color.alert_text'))
      }
      .width('100%')
      .padding({ left: 11, right: 11, top: 9, bottom: 9 })
      .backgroundColor($r('app.color.coral_soft'))
      .border({ width: 1, color: $r('app.color.alert_border') })
      .borderRadius(11)
    }
    .width('100%')
  }
}
