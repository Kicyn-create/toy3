import { CardBox, CardTitle, PillLabel, ScreenHeader, showTip } from './Common';

interface TaskItem {
  title: string;
}

@Component
export struct GrowthPage {
  @State taskDone: boolean[] = [true, true, false];
  private tasks: TaskItem[] = [
    { title: '喝一杯水' },
    { title: '按时刷牙' },
    { title: '说声晚安' }
  ];
  private weekData: number[] = [34, 42, 38, 52, 46, 62, 42];
  private weekLabels: string[] = ['一', '二', '三', '四', '五', '六', '日'];

  private doneCount(): number {
    let count: number = 0;
    for (let i: number = 0; i < this.taskDone.length; i++) {
      if (this.taskDone[i]) {
        count++;
      }
    }
    return count;
  }

  build() {
    Column({ space: 11 }) {
      ScreenHeader({
        title: '成长日记',
        subtitle: '12月 24日 – 12月 30日',
        rightIcon: '📅'
      })

      // 打卡横幅
      CardBox({ cream: true, pad: 11 }) {
        Row({ space: 10 }) {
          Image($r('app.media.nuannuan'))
            .width(68)
            .height(68)
            .objectFit(ImageFit.Contain)

          Column({ space: 4 }) {
            Text('连续打卡 7 天')
              .fontSize(14)
              .fontWeight(FontWeight.Bolder)
              .fontColor($r('app.color.green'))
            Text('已解锁 18 个成长勋章')
              .fontSize(11)
              .fontColor($r('app.color.muted'))
            PillLabel({
              text: '⭐ 今日心情：开心',
              bg: $r('app.color.gold_soft'),
              fg: $r('app.color.gold_text'),
              fontSize: 10
            })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Text('🏅').fontSize(30)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }

      // 今日任务
      CardBox({ pad: 12 }) {
        CardTitle({
          title: '今日任务',
          rightPill: `${this.doneCount()}/3 已完成`
        })
        ForEach(this.tasks, (item: TaskItem, index: number) => {
          Row({ space: 8 }) {
            Stack() {
              if (this.taskDone[index]) {
                Text('✓')
                  .fontSize(11)
                  .fontWeight(FontWeight.Bolder)
                  .fontColor($r('app.color.white'))
              }
            }
            .width(18)
            .height(18)
            .borderRadius(4)
            .backgroundColor(
              this.taskDone[index] ? $r('app.color.green_2') : $r('app.color.purple')
            )
            .align(Alignment.Center)

            Text(item.title)
              .fontSize(12.5)
              .fontColor($r('app.color.ink'))
              .layoutWeight(1)

            PillLabel({
              text: this.taskDone[index] ? '已完成' : '待完成',
              bg: this.taskDone[index] ? $r('app.color.green_soft') : $r('app.color.pill_ink_bg'),
              fg: this.taskDone[index] ? $r('app.color.green_2') : $r('app.color.ink'),
              fontSize: 10
            })
          }
          .width('100%')
          .padding({ top: 7, bottom: 7 })
          .border(index === this.tasks.length - 1 ? { width: 0 } : { width: { bottom: 1 }, color: $r('app.color.list_line') })
          .onClick(() => {
            const done: boolean = !this.taskDone[index];
            this.taskDone.splice(index, 1, done);
            showTip(done ? `已完成「${item.title}」` : `已取消「${item.title}」`);
          })
        }, (item: TaskItem) => item.title)
      }

      // 本周陪伴柱状图
      CardBox({ pad: 12 }) {
        CardTitle({ title: '本周陪伴', rightText: '分钟 / 天' })
        Row({ space: 8 }) {
          ForEach(this.weekData, (value: number, index: number) => {
            Column({ space: 4 }) {
              Column()
                .width('68%')
                .height(value * 0.85)
                .borderRadius({ topLeft: 4, topRight: 4 })
                .backgroundColor(index === 5 ? $r('app.color.coral') : $r('app.color.gold_bar'))
              Text(this.weekLabels[index])
                .fontSize(10)
                .fontColor($r('app.color.muted'))
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .justifyContent(FlexAlign.End)
          }, (value: number, index: number) => `${index}_${value}`)
        }
        .width('100%')
        .height(70)
        .alignItems(VerticalAlign.Bottom)
      }

      // 情绪与互动
      CardBox({ pad: 12 }) {
        CardTitle({ title: '情绪与互动' })
        Row({ space: 10 }) {
          Text('71% 开心 · 20% 平静 · 9% 好奇。本周互动较上周提升 21%，继续保持温柔的陪伴节奏。')
            .fontSize(11.5)
            .lineHeight(17)
            .fontColor($r('app.color.muted'))
            .layoutWeight(1)

          Stack() {
            Progress({ value: 71, total: 100, type: ProgressType.Ring })
              .color($r('app.color.coral'))
              .backgroundColor($r('app.color.gold_bar'))
              .style({ strokeWidth: 8 })
              .width(42)
              .height(42)
            Column()
              .width(26)
              .height(26)
              .borderRadius(13)
              .backgroundColor($r('app.color.paper'))
          }
          .width(42)
          .height(42)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%')
  }
}
