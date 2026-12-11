import { display } from '@kit.ArkUI';
import { PasscodeResult, checkPasscode } from '../common/Passcode';
import { isWideLayout, readVp } from '../common/WindowLayout';

enum DoorStatus {
  IDLE = 'idle',
  SUCCESS = 'success',
  FAILURE = 'failure'
}

@Entry
@Component
struct PasswordPage {
  @State input: string = '';
  @State status: DoorStatus = DoorStatus.IDLE;
  @State pulse: boolean = false;
  @State floatUp: boolean = false;
  @State message: string = '';
  @State landscape: boolean = false;
  private timerId: number = -1;

  aboutToAppear(): void {
    this.syncFromDisplay();
    this.timerId = setInterval(() => {
      this.pulse = !this.pulse;
      this.floatUp = !this.floatUp;
    }, 900);
  }

  aboutToDisappear(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private syncFromDisplay(): void {
    try {
      const current = display.getDefaultDisplaySync();
      const uiContext = this.getUIContext();
      this.applyWindowSize(uiContext.px2vp(current.width), uiContext.px2vp(current.height));
    } catch (error) {
      console.error('Failed to read the display size.');
    }
  }

  private onWindowArea(oldArea: Area, newArea: Area): void {
    if (oldArea.width === newArea.width && oldArea.height === newArea.height) {
      return;
    }
    const width = typeof newArea.width === 'number' || typeof newArea.width === 'string' ? readVp(newArea.width) : 0;
    const height = typeof newArea.height === 'number' || typeof newArea.height === 'string' ?
      readVp(newArea.height) : 0;
    this.applyWindowSize(width, height);
  }

  private applyWindowSize(width: number, height: number): void {
    if (width <= 0 || height <= 0) {
      return;
    }
    const landscape = isWideLayout(width, height);
    if (landscape !== this.landscape) {
      this.landscape = landscape;
    }
  }

  private fit(value: number): number {
    return this.landscape ? Math.round(value * 0.72) : value;
  }

  private verify(): void {
    const result: PasscodeResult = checkPasscode(this.input);
    if (result === PasscodeResult.SUCCESS) {
      this.status = DoorStatus.SUCCESS;
      this.message = '门开了！今天的惊喜已经在门口等你啦。';
    } else {
      this.status = DoorStatus.FAILURE;
      this.message = result === PasscodeResult.EMPTY ?
        '还没念口令呢，门当然不会开。' : '口令不对，门纹丝不动。再想一想那句咒语？';
    }
  }

  private reset(): void {
    this.input = '';
    this.status = DoorStatus.IDLE;
    this.message = '';
  }

  private expression(): string {
    if (this.status === DoorStatus.SUCCESS) {
      return '🤩';
    }
    if (this.status === DoorStatus.FAILURE) {
      return '😭';
    }
    return '🔮';
  }

  private expressionScale(): number {
    if (this.status === DoorStatus.SUCCESS) {
      return this.pulse ? 1.12 : 1.0;
    }
    if (this.status === DoorStatus.FAILURE) {
      return this.pulse ? 0.96 : 1.0;
    }
    return this.pulse ? 1.04 : 1.0;
  }

  private expressionAngle(): number {
    if (this.status === DoorStatus.FAILURE) {
      return this.pulse ? -5 : 5;
    }
    if (this.status === DoorStatus.SUCCESS) {
      return this.pulse ? 3 : -3;
    }
    return 0;
  }

  private expressionOffset(): number {
    if (this.status === DoorStatus.SUCCESS) {
      return this.pulse ? -7 : 0;
    }
    if (this.status === DoorStatus.FAILURE) {
      return this.pulse ? 3 : 0;
    }
    return this.pulse ? -2 : 0;
  }

  private orbColor(): string {
    if (this.status === DoorStatus.SUCCESS) {
      return '#2A6EE7D4';
    }
    if (this.status === DoorStatus.FAILURE) {
      return '#2AFF8FA3';
    }
    return '#246B5CE7';
  }

  private statusColor(): string {
    if (this.status === DoorStatus.SUCCESS) {
      return '#7CFFCB';
    }
    if (this.status === DoorStatus.FAILURE) {
      return '#FF9A9E';
    }
    return '#8E9CB2';
  }

  private statusLabel(): string {
    if (this.status === DoorStatus.SUCCESS) {
      return '大门已开启';
    }
    if (this.status === DoorStatus.FAILURE) {
      return '大门紧锁';
    }
    return '等待口令';
  }

  @Builder
  sparkle(symbol: string, x: number, y: number, size: number, color: string) {
    Text(symbol)
      .fontSize(size)
      .fontColor(color)
      .position({ x: x, y: y })
      .opacity(this.pulse ? 1 : 0.42)
      .scale({ x: this.pulse ? 1.18 : 0.86, y: this.pulse ? 1.18 : 0.86 })
      .animation({ duration: 820, curve: Curve.EaseInOut })
  }

  @Builder
  raindrop(x: number, y: number, delay: number) {
    Text('💧')
      .fontSize(this.fit(18))
      .position({ x: x, y: y })
      .translate({ y: this.floatUp ? 10 : -4 })
      .opacity(this.floatUp ? 0.9 : 0.42)
      .animation({ duration: 900, delay: delay, curve: Curve.EaseInOut })
  }

  @Builder
  headerBar() {
    Row() {
      Button() {
        Text('←')
          .fontSize(22)
          .fontColor('#FFFFFF')
      }
      .id('password-back')
      .width(42)
      .height(42)
      .padding(0)
      .borderRadius(21)
      .backgroundColor('#1FFFFFFF')
      .onClick(() => {
        try {
          this.getUIContext().getRouter().back();
        } catch (error) {
          console.error('Failed to navigate back.');
        }
      })

      Column() {
        Text('神秘口令')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
        Text('说对咒语，门后会有惊喜')
          .fontSize(11)
          .fontColor('#8F83A8')
          .margin({ top: 3 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 13 })

      Text('SECRET DOOR')
        .fontSize(9)
        .fontColor('#FFA8D2')
        .letterSpacing(1)
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        .borderRadius(20)
        .border({ width: 1, color: '#33FFA8D2' })
    }
    .width('100%')
  }

  @Builder
  orbVisual() {
    Stack({ alignContent: Alignment.Center }) {
      Circle()
        .width(this.fit(226))
        .height(this.fit(226))
        .fill(this.orbColor())
      Circle()
        .width(this.fit(194))
        .height(this.fit(194))
        .fill('#12FFFFFF')
        .stroke(this.statusColor())
        .strokeWidth(1)
        .opacity(0.8)
      Circle()
        .width(this.fit(160))
        .height(this.fit(160))
        .fill('#0DFFFFFF')

      Text(this.expression())
        .fontSize(this.fit(98))
        .scale({ x: this.expressionScale(), y: this.expressionScale() })
        .rotate({ angle: this.expressionAngle() })
        .translate({ y: this.expressionOffset() })
        .animation({ duration: 820, curve: Curve.EaseInOut })

      if (this.status === DoorStatus.SUCCESS) {
        this.sparkle('✦', this.fit(18), this.fit(26), this.fit(20), '#FFD479')
        this.sparkle('✨', this.fit(204), this.fit(48), this.fit(22), '#FFFFFF')
        this.sparkle('🎉', this.fit(28), this.fit(194), this.fit(22), '#FFD479')
        this.sparkle('✧', this.fit(210), this.fit(184), this.fit(18), '#FFA8D2')
        this.sparkle('⭐', this.fit(118), this.fit(6), this.fit(16), '#FFD479')
        this.sparkle('✦', this.fit(6), this.fit(116), this.fit(15), '#7CFFCB')
      } else if (this.status === DoorStatus.FAILURE) {
        this.raindrop(this.fit(30), this.fit(74), 0)
        this.raindrop(this.fit(212), this.fit(112), 120)
        this.raindrop(this.fit(76), this.fit(208), 220)
        Text('☁️')
          .fontSize(this.fit(22))
          .position({ x: this.fit(204), y: this.fit(24) })
          .opacity(0.85)
      }
    }
    .width(this.fit(260))
    .height(this.fit(250))
  }

  @Builder
  statusBlock() {
    Column() {
      Row({ space: 7 }) {
        Circle()
          .width(7)
          .height(7)
          .fill(this.statusColor())
        Text(this.statusLabel())
          .fontSize(12)
          .fontColor(this.statusColor())
          .letterSpacing(0.5)
      }
      .margin({ top: 2 })

      Text(this.message.length > 0 ? this.message : '门后面的小家伙，正在等一句正确的咒语。')
        .fontSize(13)
        .fontColor(this.status === DoorStatus.IDLE ? '#9487AA' : '#D9CDE8')
        .textAlign(TextAlign.Center)
        .lineHeight(21)
        .width('100%')
        .margin({ top: 12 })
    }
    .width('100%')
  }

  @Builder
  formBlock() {
    Column({ space: 12 }) {
      TextInput({
        text: this.input,
        placeholder: '在门口小声念出咒语…'
      })
        .id('passcode-input')
        .width('100%')
        .height(52)
        .fontSize(16)
        .fontColor('#FFFFFF')
        .placeholderColor('#776D8C')
        .caretColor('#FFD479')
        .backgroundColor('#13FFFFFF')
        .borderRadius(16)
        .border({
          width: 1,
          color: this.status === DoorStatus.FAILURE ? '#88FF9A9E' :
            this.status === DoorStatus.SUCCESS ? '#887CFFCB' : '#26FFFFFF'
        })
        .maxLength(16)
        .enterKeyType(EnterKeyType.Done)
        .onChange((value: string) => {
          this.input = value;
          if (this.status !== DoorStatus.IDLE) {
            this.status = DoorStatus.IDLE;
            this.message = '';
          }
        })
        .onSubmit(() => {
          this.verify();
        })

      Button(this.status === DoorStatus.FAILURE ? '再试一次' : '验证口令')
        .id('passcode-submit')
        .width('100%')
        .height(50)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1B1028')
        .backgroundColor(this.status === DoorStatus.SUCCESS ? '#7CFFCB' :
          this.status === DoorStatus.FAILURE ? '#FFA8D2' : '#FFD479')
        .borderRadius(16)
        .onClick(() => {
          if (this.status === DoorStatus.FAILURE) {
            this.reset();
          } else {
            this.verify();
          }
        })
    }
    .width('100%')
    .margin({ top: 4 })
  }

  @Builder
  hintBlock() {
    Column() {
      Row() {
        Text('小提示')
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFD479')
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })
          .borderRadius(10)
          .backgroundColor('#1AFFD479')
        Text(' 六个字，和「芝麻」有关。')
          .fontSize(12)
          .fontColor('#8E82A6')
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ top: 20 })

      if (this.status === DoorStatus.SUCCESS) {
        Text('✦  今日份的好运，已经签收  ✦')
          .fontSize(11)
          .fontColor('#7CFFCB')
          .letterSpacing(0.5)
          .margin({ top: 22 })
      } else {
        Text('✦  门不会跑，慢慢想  ✦')
          .fontSize(11)
          .fontColor('#5F5473')
          .letterSpacing(0.5)
          .margin({ top: 22 })
      }
    }
    .width('100%')
  }

  @Builder
  glassCard() {
    if (this.landscape) {
      Row() {
        this.orbVisual()
        Column() {
          this.statusBlock()
          this.formBlock()
          this.hintBlock()
        }
        .layoutWeight(1)
        .padding({ left: 8 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ top: 12, bottom: 12, left: 12, right: 12 })
      .borderRadius(28)
      .linearGradient({
        angle: 145,
        colors: [['#24FFFFFF', 0.0], ['#0EFFFFFF', 1.0]]
      })
      .border({ width: 1, color: '#1FFFFFFF' })
      .margin({ top: 22 })
    } else {
      Column() {
        this.orbVisual()
        this.statusBlock()
      }
      .width('100%')
      .padding({ top: 16, bottom: 20 })
      .borderRadius(28)
      .linearGradient({
        angle: 145,
        colors: [['#24FFFFFF', 0.0], ['#0EFFFFFF', 1.0]]
      })
      .border({ width: 1, color: '#1FFFFFFF' })
      .margin({ top: 22 })
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 155,
          colors: [['#160A2B', 0.0], ['#2C1245', 0.48], ['#0D1226', 1.0]]
        })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

      Circle()
        .width(250)
        .height(250)
        .fill('#24FFA8D2')
        .position({ x: '-12%', y: '-6%' })
      Circle()
        .width(210)
        .height(210)
        .fill('#1AFFD479')
        .position({ x: '58%', y: '28%' })
      Text('✦')
        .fontSize(18)
        .fontColor('#55FFD479')
        .position({ x: '86%', y: '8%' })
      Text('✧')
        .fontSize(13)
        .fontColor('#55FFA8D2')
        .position({ x: '8%', y: '32%' })

      Scroll() {
        Column() {
          this.headerBar()
          this.glassCard()
          if (!this.landscape) {
            this.formBlock()
            this.hintBlock()
          }
        }
        .width('100%')
        .constraintSize({ maxWidth: this.landscape ? 960 : 560 })
        .padding({ left: 22, right: 22, top: 14, bottom: 24 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#160A2B')
    .onAreaChange((oldArea: Area, newArea: Area) => {
      this.onWindowArea(oldArea, newArea);
    })
  }
}
