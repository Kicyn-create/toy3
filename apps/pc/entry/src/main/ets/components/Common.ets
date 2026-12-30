export const KEY_UI_CONTEXT: string = 'uiContext';
export const KEY_LIGHT: string = 'light';
export const KEY_VOLUME: string = 'volume';
export const KEY_BATTERY: string = 'battery';
export const KEY_INTERCOM: string = 'intercom';
export const KEY_AUTHORITY: string = 'authority';
export const KEY_POLICY_VERSION: string = 'policyVersion';
export const KEY_SYNC_COUNT: string = 'syncCount';
export const KEY_DAILY_MIN: string = 'dailyMin';
export const KEY_INTERACTIONS: string = 'interactions';

export function initAppState(): void {
  AppStorage.setOrCreate<number>(KEY_LIGHT, 60);
  AppStorage.setOrCreate<number>(KEY_VOLUME, 60);
  AppStorage.setOrCreate<number>(KEY_BATTERY, 86);
  AppStorage.setOrCreate<boolean>(KEY_INTERCOM, false);
  AppStorage.setOrCreate<string>(KEY_AUTHORITY, 'PC 管理端');
  AppStorage.setOrCreate<number>(KEY_POLICY_VERSION, 12);
  AppStorage.setOrCreate<number>(KEY_SYNC_COUNT, 0);
  AppStorage.setOrCreate<number>(KEY_DAILY_MIN, 42);
  AppStorage.setOrCreate<number>(KEY_INTERACTIONS, 18);
}

export function showTip(message: string): void {
  try {
    const uiContext: UIContext | undefined = AppStorage.get<UIContext>(KEY_UI_CONTEXT);
    if (uiContext) {
      uiContext.getPromptAction().showToast({ message: message, duration: 1800 });
    }
  } catch (error) {
    // 忽略 Toast 异常，避免影响交互
  }
}

export interface TabItem {
  icon: string;
  label: string;
}

/** 圆角标签胶囊 */
@Component
export struct PillLabel {
  text: string = '';
  bg: ResourceColor = $r('app.color.green_soft');
  fg: ResourceColor = $r('app.color.green_2');
  fontSize: number = 11;

  build() {
    Text(this.text)
      .fontSize(this.fontSize)
      .fontWeight(FontWeight.Bold)
      .fontColor(this.fg)
      .backgroundColor(this.bg)
      .padding({ left: 8, right: 8, top: 3, bottom: 3 })
      .borderRadius(999)
      .lineHeight(15)
  }
}

/** 页面标题栏 */
@Component
export struct ScreenHeader {
  title: string = '';
  subtitle: string = '';
  rightIcon: string = '';
  rightPill: string = '';
  online: boolean = false;

  build() {
    Row({ space: 8 }) {
      Column({ space: 2 }) {
        Row({ space: 7 }) {
          Text(this.title)
            .fontSize(20)
            .fontWeight(FontWeight.Bolder)
            .fontColor($r('app.color.ink'))
          if (this.online) {
            PillLabel({
              text: '● 在线',
              bg: $r('app.color.green_soft'),
              fg: $r('app.color.green_2')
            })
          }
        }
        Text(this.subtitle)
          .fontSize(11.5)
          .fontColor($r('app.color.muted'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.rightPill.length > 0) {
        PillLabel({
          text: this.rightPill,
          bg: $r('app.color.green_soft'),
          fg: $r('app.color.green_2')
        })
      } else {
        Stack() {
          Text(this.rightIcon)
            .fontSize(14)
            .fontColor($r('app.color.coral'))
        }
        .width(32)
        .height(32)
        .borderRadius(16)
        .backgroundColor($r('app.color.paper'))
        .border({ width: 1, color: $r('app.color.line') })
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
  }
}

/** 卡片容器（暖米渐变卡 / 白卡） */
@Component
export struct CardBox {
  @BuilderParam content: () => void;
  cream: boolean = false;
  pad: number = 13;

  build() {
    Column() {
      this.content()
    }
    .width('100%')
    .padding(this.pad)
    .borderRadius(16)
    .backgroundColor(this.cream ? $r('app.color.cream_card_start') : $r('app.color.paper'))
    .linearGradient({
      angle: 155,
      colors: this.cream
        ? [[$r('app.color.cream_card_start'), 0], [$r('app.color.cream_card_end'), 1]]
        : [[$r('app.color.paper'), 0], [$r('app.color.paper'), 1]]
    })
    .border({
      width: 1,
      color: this.cream ? $r('app.color.cream_card_border') : $r('app.color.line')
    })
    .shadow({
      radius: this.cream ? 0 : 10,
      color: this.cream ? Color.Transparent : '#0C3C2D1C',
      offsetX: 0,
      offsetY: 3
    })
  }
}

/** 灯光亮度 / 音量滑杆（与 AppStorage 双向同步） */
@Component
export struct SettingSlider {
  label: string = '';
  isVolume: boolean = false;
  @StorageLink(KEY_LIGHT) light: number = 60;
  @StorageLink(KEY_VOLUME) volume: number = 60;

  build() {
    Row({ space: 9 }) {
      Text(this.label)
        .fontSize(12.5)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.ink'))
        .width(62)

      Slider({
        value: this.isVolume ? this.volume : this.light,
        min: 0,
        max: 100,
        step: 1,
        style: SliderStyle.OutSet
      })
        .trackColor($r('app.color.track'))
        .selectedColor($r('app.color.coral'))
        .blockColor($r('app.color.coral'))
        .blockSize({ width: 16, height: 16 })
        .trackThickness(4)
        .layoutWeight(1)
        .onChange((value: number, mode: SliderChangeMode) => {
          if (this.isVolume) {
            this.volume = Math.round(value);
          } else {
            this.light = Math.round(value);
          }
        })

      Text(`${this.isVolume ? this.volume : this.light}%`)
        .fontSize(12.5)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.coral'))
        .width(38)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }
}

/** 卡片内小标题 */
@Component
export struct CardTitle {
  title: string = '';
  rightText: string = '';
  rightPill: string = '';
  rightPillBg: ResourceColor = $r('app.color.green_soft');
  rightPillFg: ResourceColor = $r('app.color.green_2');

  build() {
    Row() {
      Text(this.title)
        .fontSize(14)
        .fontWeight(FontWeight.Bolder)
        .fontColor($r('app.color.ink'))
      if (this.rightPill.length > 0) {
        PillLabel({
          text: this.rightPill,
          bg: this.rightPillBg,
          fg: this.rightPillFg,
          fontSize: 10
        })
      } else if (this.rightText.length > 0) {
        Text(this.rightText)
          .fontSize(10.5)
          .fontColor($r('app.color.muted'))
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .margin({ bottom: 8 })
  }
}

/** 列表分隔行 */
@Component
export struct ListLine {
  left: string = '';
  right: string = '';
  emoji: string = '';
  rightPill: string = '';
  rightPillBg: ResourceColor = $r('app.color.green_soft');
  rightPillFg: ResourceColor = $r('app.color.green_2');
  rightBold: boolean = false;
  last: boolean = false;
  onClickAction?: () => void;

  build() {
    Row({ space: 6 }) {
      if (this.emoji.length > 0) {
        Text(this.emoji).fontSize(13)
      }
      Text(this.left)
        .fontSize(12)
        .fontColor($r('app.color.ink'))
        .layoutWeight(1)
      if (this.rightPill.length > 0) {
        PillLabel({ text: this.rightPill, bg: this.rightPillBg, fg: this.rightPillFg, fontSize: 10 })
      } else {
        Text(this.right)
          .fontSize(11.5)
          .fontColor(this.rightBold ? $r('app.color.ink') : $r('app.color.muted'))
          .fontWeight(this.rightBold ? FontWeight.Bold : FontWeight.Normal)
          .textAlign(TextAlign.End)
      }
    }
    .width('100%')
    .padding({ top: 9, bottom: 9 })
    .border(this.last ? { width: 0 } : { width: { bottom: 1 }, color: $r('app.color.list_line') })
    .onClick(() => {
      if (this.onClickAction) {
        this.onClickAction();
      }
    })
  }
}
