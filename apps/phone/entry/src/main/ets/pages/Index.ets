import { LABELS, SETUP_EN } from '../services/Labels';
import { DemoDevice, ToyDevice, dayKey, stars, SETUP } from '../services/ToyDevice';
import { deviceInfo } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { VoiceNote } from './VoiceNote';

PersistentStorage.persistProp('fuVolume', 45);
PersistentStorage.persistProp('fuReminder', '19:30  亲子阅读');
PersistentStorage.persistProp('fuQuiet', true);
PersistentStorage.persistProp('fuStyle', '温柔耐心');
PersistentStorage.persistProp('fuDraft', '');

PersistentStorage.persistProp('toy_savedTasks', '["喝水","阅读","刷牙"]');
PersistentStorage.persistProp('toy_savedReward', '故事时间');
PersistentStorage.persistProp('toy_day', '');
PersistentStorage.persistProp('toy_bits', 0);
PersistentStorage.persistProp('toy_theme', 0);
PersistentStorage.persistProp('toy_minutes', 40);
PersistentStorage.persistProp('toy_age', 0);
PersistentStorage.persistProp('toy_hours', '21:30 – 07:00');
PersistentStorage.persistProp('toy_wake', '小荷小荷');
PersistentStorage.persistProp('toy_tone', 0);
PersistentStorage.persistProp('toy_memory', false);
PersistentStorage.persistProp('toy_step', 0);
PersistentStorage.persistProp('toy_english', false);
PersistentStorage.persistProp('toy_dark', false);
PersistentStorage.persistProp('toy_childNote', '');

@Entry
@Component
struct Index {
  @StorageLink('fuVolume') volume: number = 45;
  @StorageLink('fuQuiet') quiet: boolean = true;
  @StorageLink('fuReminder') reminder: string = '';
  @StorageLink('fuStyle') persona: string = '';
  @StorageLink('fuDraft') draft: string = '';
  @State role: number = 1;
  @State page: number = 0;
  @State awake: boolean = true;
  @State playing: boolean = false;
  @State alerting: boolean = false;
  @State confirmed: boolean = false;
  @State calling: boolean = false;
  @State audio: number = 0;
  @State note: string = '';
  @StorageLink('toy_savedTasks') savedTasks: string = '["喝水","阅读","刷牙"]';
  @StorageLink('toy_savedReward') savedReward: string = '故事时间';
  @StorageLink('toy_day') day: string = '';
  @StorageLink('toy_bits') bits: number = 0;
  @StorageLink('toy_theme') theme: number = 0;
  @StorageLink('toy_minutes') minutes: number = 40;
  @StorageLink('toy_age') age: number = 0;
  @StorageLink('toy_hours') hours: string = '21:30 – 07:00';
  @StorageLink('toy_wake') wake: string = '小荷小荷';
  @StorageLink('toy_tone') tone: number = 0;
  @StorageLink('toy_memory') memory: boolean = false;
  @StorageLink('toy_step') step: number = 0;
  @StorageLink('toy_english') english: boolean = false;
  @StorageLink('toy_dark') dark: boolean = false;
  @StorageLink('toy_childNote') childNote: string = '';
  @State tasks: string[] = ['喝水','阅读','刷牙'];
  @State editingTasks: string[] = ['喝水','阅读','刷牙'];
  @State editingReward: string = '故事时间';
  @State reward: string = '故事时间';
  @State from: string = '21:30';
  @State to: string = '07:00';
  @State phase: number = 0;
  @State diagnostic: string = '';
  @State wiggle: boolean = false;
  @State time: string = new Date().toTimeString().slice(0,5);
  @State ready: boolean = false;
  @State sent: boolean = false;
  @State recipient: number = 0;
  @State ended: boolean = false;
  @State holding: boolean = false;
  @State countdown: number = 3;
  @State d: number = 220;
  @State preview: string = '';
  private device: ToyDevice = new DemoDevice();
  private faceColors: string[] = ['#FFE4A1','#BBEBDF','#BBDFFF','#E0EBB0','#FFC9B1'];
  private holdTimer: number = -1;
  private clockTimer: number = -1;
  private started: number = 0;
  private themes:string[]=['福气暖阳','清新薄荷','星夜童话'];
  private ages:string[]=['3–5','6–8','9–12'];
  private steps:string[]=['机芯开机','蓝牙配网','连接 Wi-Fi','绑定小智 AI','唤醒测试'];
  private lights:string[]=['#F8BB28','#9959D6','#30AD6E','#DD4736','#84909B'];
  private phases:string[]=['等待配网','配网失败','正在聆听','正在回答','离线 · 仅唤醒'];
  private tones:string[]=['温柔姐姐','活力哥哥','软萌小羊'];
  private enTabs:string[][]=[[],['Home','Control','Growth','Care','Devices'],['Family hub','AI studio','Devices','Growth','Settings']];
  private t(zh:string,en:string):string {return this.english?en:zh;}
  private label(key:string):string {return this.english?(LABELS.get(key)??key):key;}
  private night():boolean{return (this.role===2 && this.dark)||this.theme===2;}
  private adjust(n:number):void{
    if(!this.online){this.report('模拟离线');return;}
    this.volume=Math.min(5,Math.max(0,Math.round(this.volume/14)+n))*14;
    this.device.command('音量',this.volume.toString());
  }
  private story():void{
    if(!this.online){this.report('模拟离线');return;}
    this.playing=!this.playing;this.awake=true;
    this.device.command('故事',this.playing?'播放':'暂停');
  }
  private motion():void{
    if(!this.online){this.report('模拟离线');return;}
    this.wiggle=!this.wiggle;this.device.command('动作','摇头');
  }
  @State queue: string[] = [];
  @State target: string = '实体小羊';
  @State logs: string[] = ['本地体验已启动'];
  @State online: boolean = true;
  @State widthVp: number = 1000;
  private voice: VoiceNote = new VoiceNote();
  private limit: number = -1;
  private tabs: string[][] = [['表盘','遥控','留言','打卡','求助'],['首页','遥控','成长','守护','协同'],['家庭控制中心','AI 智能工作台','超级终端与协同','成长数据中心','守护与系统管理']];
  private roles: string[] = ['儿童手表','家长手机','家庭 PC'];

  private ink(): string { return this.night() ? '#ECF6FF' : '#392B25'; }
  private paper(): string { return this.night() ? '#1B2D3C' : '#FFFEFB'; }
  private accent(): string { return this.night() ? '#137765' : this.theme===1?'#137765':'#CB4826'; }
  private muted(): string { return this.night() ? '#ADC4D4' : '#79675C'; }
  private host(): common.UIAbilityContext { return this.getUIContext().getHostContext() as common.UIAbilityContext; }
  private report(s: string): void {
    this.logs = [s, ...this.logs.slice(0, 5)];
    try { this.getUIContext().getPromptAction().showToast({ message: s }); } catch {}
  }
  private move(n: number): void {
    if (this.audio !== 0) { this.report('请先结束录音或回放'); return; }
    this.cancelHold();this.ready=false;this.ended=false;this.sent=false;
    this.page = n;
  }
  private switchRole(n: number): void {
    if (this.audio !== 0) return;
    this.cancelHold();this.ready=false;this.ended=false;this.sent=false;
    this.role = n;
    this.page = 0;
  }
  private voiceRequest: number = 0;
  private async resetVoice(): Promise<void> {
    const request = ++this.voiceRequest;
    clearTimeout(this.limit);
    this.audio = 3;
    await this.voice.close();
    if (request === this.voiceRequest) this.audio = 0;
  }
  onPageHide(): void { this.cancelHold(); this.resetVoice(); }
  private async record(): Promise<void> {
    if (this.audio === 3 || this.audio === 2) return;
    const stop = this.audio === 1;
    const request = ++this.voiceRequest;
    this.audio = 3;
    try {
      if (stop) {
        clearTimeout(this.limit);
        await this.voice.finish(this.host());
        if (request !== this.voiceRequest) return;
        this.note = '原声草稿已保存到本机';
        this.audio = 0;
      } else {
        await this.voice.start(this.host());
        if (request !== this.voiceRequest) return;
        this.audio = 1;
        this.limit = setTimeout(() => { if (this.audio === 1) this.record(); }, 60000);
      }
    } catch {
      if (request !== this.voiceRequest) return;
      this.audio = 0;
      this.note = this.t('录音未保存，请检查麦克风授权及设备支持', 'Check microphone permission and recording support');
    }
  }
  private async listen(): Promise<void> {
    if (this.audio === 2) { await this.resetVoice(); return; }
    if (this.audio !== 0) return;
    const request = ++this.voiceRequest;
    this.audio = 2;
    try {
      await this.voice.play(this.host(), (ok: boolean) => {
        if (request !== this.voiceRequest) return;
        this.note = ok ? '回放结束' : '无法播放该录音';
        this.resetVoice();
      });
    } catch {
      if (request !== this.voiceRequest) return;
      this.audio = 0;
      this.note = this.t('请检查录音草稿及设备播放支持', 'Check the recording and playback support');
    }
  }


  private cancelHold(): void {
    clearInterval(this.holdTimer);
    this.holding = false;
    this.countdown = 3;
  }
  private hold(type: TouchType): void {
    if (type === TouchType.Down && !this.holding) {
      this.holding = true;
      this.started = Date.now();
      if (this.page === 4) {
        this.holdTimer = setInterval(() => {
          const left = 3000 - (Date.now() - this.started);
          if (left > 0) {
            this.countdown = Math.ceil(left / 1000);
          } else {
            this.cancelHold();
            this.alerting = true;
            this.confirmed = false;
            this.ended = true;
            this.logs = ['儿童手表 · 本机求助演练', ...this.logs.slice(0, 5)];
          }
        }, 50);
      }
    } else if (type === TouchType.Up || type === TouchType.Cancel) {
      if (this.holding && this.page === 2 && type === TouchType.Up && Date.now() - this.started >= 250) {
        this.ready = true;
      }
      this.cancelHold();
    }
  }
  private checkDay(): void {
    if (this.day !== dayKey()) {
      this.bits = 0;
      this.day = dayKey();
    }
  }
  aboutToAppear(): void {
    this.tasks=JSON.parse(this.savedTasks) as string[];
    this.reward=this.savedReward;
    this.editingReward=this.savedReward;
    this.editingTasks=this.tasks.slice();
    this.from=this.hours.split(' – ')[0];
    this.to=this.hours.split(' – ')[1];
    this.checkDay();
    this.clockTimer = setInterval(() => {
      this.time = new Date().toTimeString().slice(0, 5);
      this.checkDay();
    }, 1000);
  }
  aboutToDisappear(): void {
    clearInterval(this.clockTimer);
    this.cancelHold();
    this.resetVoice();
  }
  @Builder
  watchText(s: string, size: number) {
    Text(s).fontSize(this.d * size).fontColor('#492F28').fontWeight(FontWeight.Bold)
      .maxLines(1).textAlign(TextAlign.Center)
  }
  @Builder
  pill(s: string, f: () => void, color: string = '#FFFFFF') {
    Button(s).height(this.d * 0.126).fontSize(this.d * 0.056).padding({left:this.d*0.046,right:this.d*0.046})
      .fontColor(color === '#FFFFFF' ? '#492F28' : '#FFFFFF').backgroundColor(color).onClick(f)
  }
  @Builder
  holdButton() {
    Button(this.page === 2 ? (this.holding?this.t('松手预览','Release'):this.t('按住说话','Hold')) :
      (this.holding?this.countdown+this.t(' 秒','s'):this.t('长按 3 秒','Hold 3s')), { type:ButtonType.Circle })
      .width(this.d*0.32).height(this.d*0.32).fontSize(this.d*0.059).backgroundColor(this.page===2?'#236696':'#CE422A')
      .onTouch((e:TouchEvent)=>{this.hold(e.type);})
  }
  @Builder
  watchFace() {
    Column({space:this.d*0.021}) {
      if (this.page === 0) {
        this.watchText(this.time,0.105)
        this.watchText('★  '+stars(this.bits)+' / 3   '+this.t('今日小星星','Stars'),0.048)
        Image($r('app.media.fu_sheep')).width('54%').height('37%').objectFit(ImageFit.Contain)
        Row({space:5}) {
          this.pill(this.t('留言','Note'),()=>{this.move(2);},'#D94828')
          this.pill(this.t('求助','Help'),()=>{this.move(4);})
        }
      } else if(this.page===1) {
        this.watchText(this.t('遥控小羊','Controls'),0.069)
        Image($r('app.media.fu_sheep')).width('35%').height('22%').objectFit(ImageFit.Contain)
          .rotate({angle:this.wiggle?14:0}).animation({duration:250})
        Row({space:5}) {
          this.pill('−',()=>{this.adjust(-1);})
          this.watchText(this.t('音量 ','Vol ')+Math.round(this.volume/14)+'/5',0.053)
          this.pill('＋',()=>{this.adjust(1);})
        }
        Row({space:5}) {
          this.pill(this.playing?this.t('暂停','Stop'):this.t('听故事','Story'),()=>{this.story();},'#286DA4')
          this.pill(this.t('动一动','Move'),()=>{this.motion();})
        }
        this.watchText(this.online?this.t('模拟控制','Demo'):this.t('模拟离线','Offline'),0.044)
      } else if(this.page===2) {
        this.watchText(this.t('亲子留言','Family'),0.068)
        Row({space:5}) {
          this.pill(this.t('妈妈','Mom'),()=>{this.recipient=0;this.ready=false;this.sent=false;},this.recipient===0?'#286DA4':'#FFFFFF')
          this.pill(this.t('爸爸','Dad'),()=>{this.recipient=1;this.ready=false;this.sent=false;},this.recipient===1?'#286DA4':'#FFFFFF')
        }
        if(this.ready) {
          this.watchText(this.recipient===0?this.t('发给妈妈吗？','To Mom?'):this.t('发给爸爸吗？','To Dad?'),0.056)
          this.pill(this.t('确认模拟发送','Simulate'),()=>{
            this.childNote=this.recipient===0?'妈妈':'爸爸';this.sent=true;this.ready=false;
          },'#286DA4')
          this.pill(this.t('重来','Retry'),()=>{this.ready=false;})
        } else {
          this.holdButton()
          this.watchText(this.sent?this.t('模拟发送完成','Demo sent'):this.t('演示 · 不录音','Demo only'),0.046)
        }
      } else if(this.page===3) {
        this.watchText('★ '+stars(this.bits)+'/3  '+this.t('今日任务','Today'),0.06)
        ForEach([0,1,2],(i:number)=>{
          Row(){
            Text(this.label(this.tasks[i])).fontSize(this.d*0.054).maxLines(1).fontColor('#492F28').layoutWeight(1)
            Text((this.bits & (1<<i))!==0?'✓':this.t('打卡','+')).fontSize(this.d*0.052).fontColor('#11674D')
          }.width('61%').height('13%').padding({left:this.d*0.05,right:this.d*0.05}).backgroundColor('#FFFFFF')
            .borderRadius(50).onClick(()=>{this.checkDay();this.bits=this.bits^(1<<i);})
        })
        this.watchText(this.bits===7?'★ '+this.label(this.reward)+' ★':this.t('再点一次可撤销','Tap to undo'),0.045)
      } else {
        this.watchText(this.t('找家长','Help'),0.07)
        if(this.ended) {
          this.watchText(this.t('演示结束 · 未发送','Demo only'),0.055)
        } else {
          this.holdButton()
          this.watchText(this.t('模拟求助 · 松手取消','Demo · release to stop'),0.046)
        }
        this.pill(this.t('返回','Back'),()=>{this.move(0);})
      }
      Row({space:4}) {
        ForEach([0,1,2,3,4],(i:number)=>{
          Row().height(this.d*0.018).width(this.d*(this.page===i?0.05:0.018)).borderRadius(6)
            .backgroundColor(this.page===i?'#593828':'#59382844')
        })
      }
    }.width(this.d).height(this.d).justifyContent(FlexAlign.Center).borderRadius(this.d/2).clip(true)
      .linearGradient({angle:180,colors:[[this.faceColors[this.page],0],['#FFFCF2',1]]})
      .gesture(PanGesture({direction:PanDirection.Horizontal,distance:24}).onActionStart(()=>{
        this.cancelHold();
      }).onActionEnd((event:GestureEvent)=>{this.move((this.page+(event.offsetX<0?1:4))%5);}))
  }

  @Builder
  tasksPanel() {
    Column({space:10}) {
      this.heading(this.t('儿童手表 · 今日任务','Watch · Today')+'  ★ '+stars(this.bits)+'/3')
      ForEach([0,1,2],(i:number)=>{
        Row({space:8}) {
          Text((this.bits & (1<<i))!==0?'★':'☆').fontColor('#DB892F').fontSize(22)
          TextInput({text:this.editingTasks[i]}).maxLength(6).layoutWeight(1).onChange((s:string)=>{
            this.editingTasks[i]=s;
          })
        }
      })
      this.caption(this.t('集齐三颗星的奖励','Three-star reward'))
      TextInput({text:this.editingReward}).maxLength(8).onChange((s:string)=>{this.editingReward=s;})
      this.action(this.t('更新手表任务','Update tasks'),()=>{
        if(this.editingTasks.some((s:string)=>s.trim()==='')||!this.editingReward.trim()){this.report('请填写任务与奖励');return;}
        for(let i=0;i<3;i++){
          if(this.tasks[i]!==this.editingTasks[i].trim())this.bits=this.bits & ~(1<<i);
        }
        this.tasks=this.editingTasks.map((name:string)=>name.trim());
        this.reward=this.editingReward.trim();
        this.savedTasks=JSON.stringify(this.tasks);
        this.savedReward=this.reward;
        this.report('已保存至本机手表预览');
      })
      this.caption(this.t('本机预览同步 · 每日重置星星','Local preview · resets daily'))
    }.width('100%').padding(16).backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  setupPanel(){
    Column({space:12}){
      this.heading(this.t('添加小羊  ·  WS63','Set up  ·  WS63'))
      this.caption(this.t('配网与绑定引导 · 不读取密码或激活码','Guide only · no credentials collected'))
      Progress({value:this.step,total:5,type:ProgressType.Linear}).color(this.accent()).width('90%')
      if(this.step<5){
        this.heading((this.step+1)+'/5   '+this.label(this.steps[this.step]))
        Text(this.english?SETUP_EN[this.step]:SETUP[this.step]).fontSize(16).lineHeight(25).fontColor(this.ink()).width('100%')
        Row({space:10}){
          if(this.step>0){this.action(this.t('上一步','Back'),()=>{this.step--;})}
          this.action(this.step===4?this.t('完成引导','Finish'):this.t('下一步','Next'),()=>{this.step++;})
        }
      }else{
        this.caption(this.t('已读完引导，实际连接状态请在设备控制台确认。','Check the device console for actual status.'))
        this.action(this.t('重新配网','Restart'),()=>{this.step=0;})
      }
    }.padding(18).width('100%').backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  lab(){
    Column({space:12}){
      this.heading(this.t('设备联调工作台','Device lab'))
      this.caption('WS63  /  HI-AI   ·   BLE  /  Wi-Fi  /  MQTT')
      this.action(this.t('连接诊断','Diagnostics'),()=>{this.diagnostic=this.device.diagnose();})
      if(this.diagnostic){this.caption(this.diagnostic)}
      this.heading(this.t('指示灯演练','LED simulator'))
      Row({space:10}){
        Row().width(28).height(28).borderRadius(14).backgroundColor(this.lights[this.phase])
        this.caption(this.label(this.phases[this.phase]))
      }
      this.action(this.t('切换模拟状态','Next state'),()=>{this.phase=(this.phase+1)%this.phases.length;})
      this.caption(this.t('示例状态 · 未读取机芯串口','Demo · no serial connection'))
    }.padding(16).width('100%').backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  settings(){
    Column({space:12}){
      this.heading(this.t('守护规则','Family rules'))
      this.caption(this.t('每日限额 ','Daily limit ')+this.minutes+' min')
      Slider({min:10,max:120,value:this.minutes,step:5}).selectedColor(this.accent()).onChange((v:number)=>{this.minutes=v;})
      this.action(this.t('内容分级 · ','Age group · ')+this.ages[this.age],()=>{this.age=(this.age+1)%3;})
      this.caption(this.t('夜间免打扰 · 起止时间','Quiet hours · start / end'))
      Row({space:8}){
        TextInput({text:this.from}).maxLength(5).layoutWeight(1).onChange((s:string)=>{this.from=s;})
        TextInput({text:this.to}).maxLength(5).layoutWeight(1).onChange((s:string)=>{this.to=s;})
      }
      this.action(this.t('保存时段','Save hours'),()=>{
        const format=/^([01]\d|2[0-3]):[0-5]\d$/;
        if(!format.test(this.from)||!format.test(this.to)||this.from===this.to){this.report('请填写不同的 HH:mm 时间');return;}
        this.hours=this.from+' – '+this.to;this.report('已保存到本机');
      })
      this.heading(this.t('家庭成员','Family members'))
      this.caption(this.t('妈妈 / 爸爸 · 管理玩偶与任务','Mom / Dad · manage toy and tasks'))
      this.caption(this.t('儿童 · 手表遥控、留言、打卡、求助','Child · controls, notes, tasks and help'))
      this.caption(this.t('规则仅保存到本机，不会限制实物','Local only · not enforced on toy'))
      this.action(this.t('主题 · ','Theme · ')+this.label(this.themes[this.theme]),()=>{this.theme=(this.theme+1)%3;this.dark=false;})
    }.padding(16).width('100%').backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  heading(s: string) {
    Text(s).fontSize(this.role === 0 ? 17 : 19).fontWeight(FontWeight.Bold).fontColor(this.ink())
  }
  @Builder
  caption(s: string) {
    Text(s).fontColor(this.muted()).fontSize(this.role === 0 ? 12 : 14).textAlign(TextAlign.Center)
  }
  @Builder
  action(s: string, fn: () => void) {
    Button(s).fontSize(this.role === 0 ? 13 : 15).height(this.role === 0 ? 34 : 42)
      .backgroundColor(this.accent()).fontColor(Color.White).onClick(fn)
  }
  @Builder
  controls() {
    Column({space: 10}) {
      Image($r('app.media.fu_sheep')).height(92).width(110).objectFit(ImageFit.Contain)
        .rotate({angle:this.wiggle?14:0}).animation({duration:250})
      this.heading(this.t('玩具音量  ','Volume ') + this.volume + '%')
      Slider({value:this.volume,min:0,max:70,step:5}).selectedColor(this.accent()).width('92%')
        .onChange((v:number) => { if(this.online){this.volume = v; this.device.command('音量',v.toString());} })
      this.action(this.awake ? this.t('让小羊休眠','Sleep') : this.t('唤醒小羊','Wake up'), () => {
        if (!this.online) { this.report('演示离线 · 无法控制'); return; } this.awake = !this.awake; this.device.command('唤醒',this.awake.toString());
        if (!this.awake) this.playing = false;
      })
      this.action(this.playing ? this.t('暂停故事','Pause') : this.t('播放故事','Play story'), () => { this.story(); })
      this.action(this.t('小羊动一动','Move'),()=>{this.motion();this.report(this.online?'模拟摇头':this.t('演示离线','Offline demo'));})
      this.action(this.t('响铃查找','Find toy'), () => { this.report('演示 · 查找请求未发送至实物'); })
    }.width('100%').padding(14).backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  communication() {
    Column({space:12}) {
      this.heading(this.t('亲子信箱','Family inbox'))
      if(this.childNote){
        this.caption(this.t('儿童手表 → ','Watch → ')+this.label(this.childNote)+this.t(' · 模拟留言，无录音',' · Demo only'))
        this.action(this.t('标为已读','Mark read'),()=>{this.childNote='';})
      }
      this.caption(this.t('孩子 · 示例留言','Sample from child'))
      Text(this.t('“妈妈，今天我考了一百分！”','Mom, I got full marks today!')).fontColor(this.ink()).fontSize(16).textAlign(TextAlign.Center)
      this.action(this.audio === 1 ? this.t('结束录音','Finish') : this.t('录制回复','Record reply'), () => { this.record(); })
      this.action(this.audio === 2 ? this.t('停止回放','Stop') : this.t('试听草稿','Play draft'), () => { this.listen(); })
      this.caption(this.audio === 1 ? this.t('正在录音 · 最长 60 秒','Recording · up to 60 s') : this.note || this.t('本机保存最新一条录音','Latest recording saved locally'))
      this.action(this.t('删除草稿','Delete draft'), () => {
        if (this.audio !== 0) return;
        try { fs.unlinkSync(this.host().filesDir + '/parent.m4a'); this.note='录音已删除'; }
        catch { this.note='未找到可删除的录音'; }
      })
      this.action(this.calling ? this.t('结束模拟呼叫','End call') : this.t('模拟呼叫小羊','Simulate call'), () => { if(!this.online){this.report('模拟离线');return;}this.calling = !this.calling; })
      if (this.calling) { this.caption(this.t('演示 · 等待孩子接听，未传输声音','Waiting · no audio transmitted')) }
      if (this.role !== 0) {
        TextInput({text:this.draft,placeholder:this.t('想让小羊转达的话','Type a message')}).maxLength(120).onChange((s:string) => { this.draft=s; })
        this.action(this.t('放入演示队列','Queue locally'), () => {
          if (!this.draft.trim()) return;
          this.queue = [...this.queue, this.draft.trim()];
          this.draft = '';
          this.report('已加入本机演示队列');
        })
      }
      ForEach(this.queue, (s:string, idx:number) => {
        Text(this.t('待发 · ','Queued · ') + s).fontColor(this.ink())
        this.action(this.t('撤销','Undo'), () => { this.queue=this.queue.filter((v:string,j:number) => j!==idx); })
      }, (s:string,idx:number) => idx.toString()+s)
    }.padding(16).width('100%').backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  guard() {
    Column({space:14}) {
      this.heading(this.alerting ? this.t('儿童手表求助演练','Watch help drill') : this.confirmed ? this.t('家长已确认','Acknowledged') : this.t('暂无求助','No alerts'))
      this.caption(this.t('家庭守护 · 模拟事件','Family safety · simulation'))
      this.action(this.alerting ? this.t('确认收到','Acknowledge') : this.t('演练求助','Try help drill'), () => {
        this.confirmed=this.alerting;
        this.alerting=!this.alerting;
        this.report(this.alerting ? '模拟求助已触发' : '本机已确认');
      })
      this.caption(this.t('联系人　妈妈 / 爸爸','Contacts · Mom / Dad'))
      this.caption(this.t('未接入定位设备','No location service'))
    }.width('100%').padding(16).backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  plan() {
    Column({space:12}) {
      this.heading(this.t('今日提醒','Today'))
      Text(this.reminder).fontColor(this.ink()).fontSize(18).textAlign(TextAlign.Center)
      if (this.role!==0) {
        TextInput({text:this.reminder,placeholder:this.t('时间和提醒内容','Time and reminder')}).maxLength(48).onChange((s:string)=>{this.reminder=s;})
        this.caption(this.t('自动保存在本机 · 尚未下发到玩具','Local reminder only'))
        this.action(this.quiet?this.t('关闭免打扰','Disable quiet hours'):this.t('开启免打扰','Enable quiet hours'),()=>{this.quiet=!this.quiet;})
      }
      this.caption(this.quiet?this.hours+this.t('  免打扰','  Quiet hours'):this.t('免打扰已关闭','Quiet hours off'))
      this.caption(this.online?this.t('设备电量 82% · 示例','82% · sample'):this.t('设备离线 · 示例','Offline · demo'))
    }.width('100%').padding(15).backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  homePanel() {
    Column({space:9}) {
      this.caption(this.online ? this.t('示例在线　·　82%','Online · 82% · demo') : this.t('演示离线','Offline demo'))
      Image($r('app.media.fu_sheep')).height(this.role===0?76:166).width('92%').objectFit(ImageFit.Contain)
      this.heading(!this.awake?this.t('休眠中','Asleep'):this.playing?this.t('故事播放中','Story playing'):this.t('福气小羊','Fu Lamb'))
      this.caption(this.t('家庭客厅　 /　 ','Living room / ')+this.label(this.persona))
      Row({space:8}){
        this.action(this.role===1?this.t('遥控','Controls'):this.t('设备','Devices'),()=>{this.move(this.role===1?1:2);})
        this.action(this.t('今日任务','Tasks')+' '+stars(this.bits)+'/3',()=>{this.move(this.role===1?2:3);})
      }
    }.padding(10).width('100%').backgroundColor(this.night()?this.paper():this.theme===1?'#C6F1DD':'#FFE9CE').borderRadius(25)
  }
  @Builder
  stylePanel() {
    Column({space:12}) {
      this.heading(this.t('陪伴性格','Personality'))
      TextInput({text:this.wake,placeholder:this.t('唤醒词','Wake word')}).maxLength(12).onChange((s:string)=>{this.wake=s;this.preview='';})
      this.action(this.t('音色 · ','Voice · ')+this.label(this.tones[this.tone]),()=>{this.tone=(this.tone+1)%3;this.preview='';})
      this.action(this.memory?this.t('偏好记忆 · 开','Memory on'):this.t('偏好记忆 · 关','Memory off'),()=>{this.memory=!this.memory;})
      ForEach(['温柔耐心','幽默活泼','循循善诱'], (s:string)=>{
        Button((this.persona===s?'✓　':'')+this.label(s)).backgroundColor(this.persona===s?this.accent():this.paper())
          .fontColor(this.persona===s?Color.White:this.ink()).onClick(()=>{this.persona=s;this.preview='';})
      })
      this.action(this.t('模拟试问','Test prompt'),()=>{if(!this.wake.trim()){this.report('请填写唤醒词');return;}this.preview=this.wake+' · '+this.label(this.tones[this.tone])+' · '+this.label(this.persona);})
      if(this.preview){this.caption(this.preview)}
      this.caption(this.t('本机设置 · 示例回答，未连接 AI','Local sample · AI disconnected'))
      if(this.preview){
      Text(this.persona==='温柔耐心'?this.t('我们慢慢来，先说说今天的心情吧。','How are you feeling today?'):this.persona==='幽默活泼'?this.t('小小探险家，今天发现了什么？','What did you discover today?'):this.t('你想从哪一步开始？','Where would you like to begin?')).fontColor(this.ink())
      }
    }.padding(18).width('100%').backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  syncPanel() {
    Column({space:14}) {
      this.heading(this.t('家庭设备　 /　 模拟调度','Family devices · demo'))
      this.caption(this.online?this.t('Wi-Fi 直连玩具 · 手机与手表协同','Simulated Wi-Fi and watch link'):this.t('小羊离线 · 暂停下发','Offline · paused'))
      Image($r('app.media.fu_sheep')).height(110).objectFit(ImageFit.Contain)
      ForEach(['儿童手表','家长手机','家庭 PC','实体小羊'],(s:string)=>{
        Button((s===this.target?'✓　':'')+this.label(s)).onClick(()=>{this.target=s;})
          .backgroundColor(this.target===s?this.accent():this.paper()).fontColor(this.target===s?Color.White:this.ink())
      })
      this.action(this.t('演示接续到','Resume on ')+this.label(this.target),()=>{
        if(!this.online){this.report('玩具离线，保留原播放进度');return;}
        this.report(this.device.transfer(this.target,'08:35'));
      })
      this.action(this.online?this.t('模拟断网','Go offline'):this.t('模拟重连','Reconnect'),()=>{this.online=!this.online; if(!this.online){this.playing=false;this.calling=false;}})
    }.width('100%').padding(18).backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  chart() {
    Column({space:15}) {
      this.heading(this.t('本周陪伴　140 分钟','This week · 140 min'))
      this.caption(this.t('每日时长  /  分钟 · 示例数据','Daily minutes · sample'))
      Row({space:5}) {
        ForEach([12,20,15,26,18,30,19],(v:number,k:number)=>{
          Column({space:5}){
            Text(v.toString()).fontColor(this.muted()).fontSize(12)
            Row().height(v*4).width(16).borderRadius(6).backgroundColor('#32B899')
            Text(this.t('一二三四五六日','MTWTFSS').charAt(k)).fontColor(this.muted()).fontSize(12)
          }.layoutWeight(1)
        })
      }.height(175).alignItems(VerticalAlign.Bottom).width('100%')
      this.caption(this.t('亲子阅读  4 次　·　英语练习  6 次','Reading × 4 · English × 6'))
    }.padding(18).width('100%').backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  historyPanel() {
    Column({space:12}) {
      this.heading(this.t('本机操作记录','Local activity'))
      ForEach(this.logs,(s:string)=>{this.caption(s)},(s:string,k:number)=>s+k)
    }.padding(18).width('100%').backgroundColor(this.paper()).borderRadius(22)
  }
  @Builder
  bodyPanel() {
    if(this.role===1){
      if(this.page===0){this.homePanel()
        this.communication()}
      else if(this.page===1){this.controls()
        this.stylePanel()}
      else if(this.page===2){this.chart()
        this.tasksPanel()
        this.plan()}
      else if(this.page===3){this.guard()
        this.settings()
        this.plan()}
      else {this.setupPanel()
        this.syncPanel()
        this.historyPanel()}
    } else {
      this.leftPanel()
      this.rightPanel()
    }
  }
  @Builder
  leftPanel(){
    if(this.page===0){this.homePanel()
      this.controls()}
    else if(this.page===1){this.stylePanel()}
    else if(this.page===2){this.syncPanel()}
    else if(this.page===3){this.chart()}
    else {this.guard()
      this.settings()}
  }
  @Builder
  rightPanel(){
    if(this.page===0){this.guard()
      this.communication()}
    else if(this.page===1){this.communication()}
    else if(this.page===2){this.lab()
      this.historyPanel()}
    else if(this.page===3){this.tasksPanel()
      this.plan()}
    else {this.plan()
      this.historyPanel()}
  }

  @Builder
  menu() {
    ForEach(this.tabs[this.role],(s:string,k:number)=>{
      Text(this.english?this.enTabs[this.role][k]:s).fontSize(this.role===2?16:14).fontWeight(FontWeight.Bold)
        .fontColor(this.page===k?Color.White:this.ink()).padding(10).borderRadius(15)
        .backgroundColor(this.page===k?this.accent():Color.Transparent).onClick(()=>{this.move(k);})
    },(s:string)=>s)
  }

  build() {
    if(this.role===0){
      Column({space:12}){
        Stack(){
          this.watchFace()
        }.width('100%').layoutWeight(1).onAreaChange((old:Area,area:Area)=>{
          this.d=Math.min(Number(area.width),Number(area.height),deviceInfo.deviceType==='wearable'?800:410);
        })
        if(deviceInfo.deviceType!=='wearable'){
          Row({space:6}){
            this.pill('‹',()=>{this.move((this.page+4)%5);})
            Text(this.tabs[0][this.page]+' · 模拟').fontColor('#FFF2D8')
            this.pill('›',()=>{this.move((this.page+1)%5);})
          }
          Row({space:10}){
            this.action('家长手机',()=>{this.switchRole(1);})
            this.action('家庭 PC',()=>{this.switchRole(2);})
          }.padding({bottom:20})
        }
      }.width('100%').height('100%').backgroundColor('#211D1C')
    }else{
    Row() {
      if(this.role===2 && this.widthVp>720){
        Column({space:22}){
          Image($r('app.media.fu_sheep')).width(82).height(82).objectFit(ImageFit.Contain)
          this.heading(this.t('福气小羊','Fu Lamb'))
          this.menu()
        }.padding({top:32}).width(190).height('100%').backgroundColor(this.paper())
      }
      Column() {
        Row() {
          Text(this.english?this.enTabs[this.role][this.page]:this.tabs[this.role][this.page])
            .fontSize(19).fontWeight(FontWeight.Bold).fontColor(this.ink()).layoutWeight(1)
          Text(this.t('本机演示','Demo')).fontSize(11).fontColor(this.muted())
          Button(this.english?'中':'EN').fontSize(12).height(32).backgroundColor(this.accent())
            .margin({left:8}).onClick(()=>{this.english=!this.english;})
          if(this.role===2){this.action(this.night()?this.t('浅色','Light'):this.t('深色','Dark'),()=>{
            if(this.theme===2)this.theme=0;
            else this.dark=!this.dark;
          })}
        }.width('100%').padding(16)
        Scroll(){
          Column({space:14}) {
            if(this.alerting && ((this.role===1 && this.page!==3)||(this.role===2 && this.page!==0 && this.page!==4))){
              this.action(this.t('演示求助 · 确认收到','Acknowledge demo alert'),()=>{this.alerting=false;this.confirmed=true;this.report('本机已确认');})
            }
            if(this.role===2 && this.widthVp>900){
              Row({space:18}){
                Column({space:16}){
                  this.leftPanel()
                }.layoutWeight(3)
                Column({space:16}){
                  this.rightPanel()
                }.layoutWeight(2)
              }.width('100%').alignItems(VerticalAlign.Top)
            } else {
              this.bodyPanel()
            }
            this.caption(this.t('本地体验 · 未连接玩具','Local demo · toy disconnected'))
          }.width('100%').padding({left:this.role===0?24:16,right:this.role===0?24:16,bottom:this.role===0?56:20})
        }.layoutWeight(1).width('100%').scrollBar(BarState.Off)
        if(this.role===1 || (this.role===2 && this.widthVp<=720)){
          Scroll(){
            Row({space:5}){this.menu()}.constraintSize({minWidth:'100%'}).justifyContent(FlexAlign.SpaceEvenly)
          }.height(66).width('100%').scrollable(ScrollDirection.Horizontal).backgroundColor(this.paper())
        }
      }.layoutWeight(1).height('100%')
    }.width('100%').height('100%').backgroundColor(this.night()?'#101B28':this.theme===1?'#E0F5EB':'#FFF6E9')
      .onAreaChange((oldValue:Area,newValue:Area)=>{this.widthVp=Number(newValue.width);})
    }
  }
}


