@Component
struct ActionCard {
  emoji: string = '✨';
  title: string = '';
  description: string = '';
  tag: string = '';
  accent: string = '#6EE7D4';
  glow: string = '#1A6EE7D4';
  cardId: string = '';
  onTap: () => void = () => {
  };
  @State pressed: boolean = false;

  build() {
    Column() {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Circle()
            .width(54)
            .height(54)
            .fill(this.glow)
          Text(this.emoji)
            .fontSize(28)
        }
        .width(54)
        .height(54)

        Column() {
          Text(this.title)
            .fontSize(21)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
          Text(this.tag)
            .fontSize(11)
            .fontColor(this.accent)
            .letterSpacing(1)
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 14 })

        Stack({ alignContent: Alignment.Center }) {
          Circle()
            .width(36)
            .height(36)
            .fill('#14FFFFFF')
            .stroke(this.accent)
            .strokeWidth(1)
          Text('→')
            .fontSize(18)
            .fontColor(this.accent)
        }
        .width(36)
        .height(36)
      }
      .width('100%')

      Text(this.description)
        .fontSize(14)
        .fontColor('#B9C4D6')
        .lineHeight(21)
        .margin({ top: 16 })
        .width('100%')

      Row() {
        Text('立即进入')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.accent)
        Text('  ·  ')
          .fontSize(13)
          .fontColor('#526078')
        Text('点一下就好')
          .fontSize(12)
          .fontColor('#7E8CA3')
      }
      .margin({ top: 18 })
      .width('100%')
    }
    .id(this.cardId)
    .width('100%')
    .padding(20)
    .borderRadius(26)
    .linearGradient({
      angle: 135,
      colors: [['#1E2A3E', 0.0], ['#141C2B', 1.0]]
    })
    .border({ width: 1, color: '#1FFFFFFF' })
    .shadow({ radius: 24, color: '#40000000', offsetX: 0, offsetY: 12 })
    .scale({ x: this.pressed ? 0.972 : 1, y: this.pressed ? 0.972 : 1 })
    .animation({ duration: 110, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressed = false;
      }
    })
    .onClick(() => {
      this.onTap();
    })
  }
}

@Entry
@Component
struct Index {
  @State appeared: boolean = false;

  aboutToAppear(): void {
    setTimeout(() => {
      this.appeared = true;
    }, 60);
  }

  private openGame(): void {
    try {
      this.getUIContext().getRouter().pushUrl({ url: 'pages/GamePage' });
    } catch (error) {
      console.error('Failed to open the game page.');
    }
  }

  private openPassword(): void {
    try {
      this.getUIContext().getRouter().pushUrl({ url: 'pages/PasswordPage' });
    } catch (error) {
      console.error('Failed to open the passcode page.');
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 160,
          colors: [['#0B1020', 0.0], ['#151A33', 0.52], ['#0A1424', 1.0]]
        })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

      Circle()
        .width(260)
        .height(260)
        .fill('#286EE7D4')
        .position({ x: -98, y: -86 })
      Circle()
        .width(220)
        .height(220)
        .fill('#24FF9ECF')
        .position({ x: 230, y: 120 })
      Circle()
        .width(170)
        .height(170)
        .fill('#1AFFD479')
        .position({ x: -50, y: 590 })

      Text('✦')
        .fontSize(20)
        .fontColor('#66FFD479')
        .position({ x: 312, y: 64 })
      Text('✧')
        .fontSize(14)
        .fontColor('#667BE0D2')
        .position({ x: 42, y: 178 })
      Text('✦')
        .fontSize(12)
        .fontColor('#66FF9ECF')
        .position({ x: 330, y: 438 })

      Scroll() {
        Column() {
          Row() {
            Row() {
              Stack({ alignContent: Alignment.Center }) {
                Circle()
                  .width(38)
                  .height(38)
                  .fill('#1AFFFFFF')
                  .stroke('#3DFFFFFF')
                  .strokeWidth(1)
                Text('✦')
                  .fontSize(17)
                  .fontColor('#FFD479')
              }
              .width(38)
              .height(38)

              Text('MAGIC PLAYGROUND')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor('#9FB0C8')
                .letterSpacing(1.8)
                .margin({ left: 12 })
            }
            .layoutWeight(1)

            Text('HARMONYOS')
              .fontSize(9)
              .fontColor('#6EE7D4')
              .letterSpacing(1.2)
              .padding({ left: 10, right: 10, top: 5, bottom: 5 })
              .borderRadius(20)
              .border({ width: 1, color: '#336EE7D4' })
          }
          .width('100%')
          .opacity(this.appeared ? 1 : 0)
          .translate({ y: this.appeared ? 0 : 12 })
          .animation({ duration: 420, curve: Curve.EaseOut })

          Column() {
            Text('奇趣')
              .fontSize(48)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .letterSpacing(2)
            Row() {
              Text('小宇宙')
                .fontSize(48)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFD479')
                .letterSpacing(2)
              Text('。')
                .fontSize(48)
                .fontWeight(FontWeight.Bold)
                .fontColor('#6EE7D4')
            }
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .margin({ top: 28 })
          .opacity(this.appeared ? 1 : 0)
          .translate({ y: this.appeared ? 0 : 24 })
          .animation({ duration: 520, delay: 70, curve: Curve.EaseOut })

          Text('两个小小的入口，通往一点点快乐。\n挑一个，进去玩一会儿吧。')
            .fontSize(15)
            .fontColor('#AEBACE')
            .lineHeight(24)
            .width('100%')
            .margin({ top: 14 })
            .opacity(this.appeared ? 1 : 0)
            .translate({ y: this.appeared ? 0 : 20 })
            .animation({ duration: 520, delay: 130, curve: Curve.EaseOut })

          Column({ space: 16 }) {
            ActionCard({
              emoji: '🎮',
              title: '2048 方块',
              description: '滑动或点击方向键，把相同数字合并起来。看看你能不能走到 2048。',
              tag: '滑动 · 合并 · 挑战',
              accent: '#6EE7D4',
              glow: '#246EE7D4',
              cardId: 'home-game-link',
              onTap: () => {
                this.openGame();
              }
            })

            ActionCard({
              emoji: '🚪',
              title: '神秘口令',
              description: '门后藏着一个小小的惊喜。说出正确的咒语，看看它会给你什么表情。',
              tag: '输入 · 验证 · 惊喜',
              accent: '#FFA8D2',
              glow: '#24FFA8D2',
              cardId: 'home-passcode-link',
              onTap: () => {
                this.openPassword();
              }
            })
          }
          .width('100%')
          .margin({ top: 34 })
          .opacity(this.appeared ? 1 : 0)
          .translate({ y: this.appeared ? 0 : 30 })
          .animation({ duration: 560, delay: 190, curve: Curve.EaseOut })

          Row() {
            Text('✦')
              .fontSize(12)
              .fontColor('#526078')
            Text('  愿你今天也遇到一点小惊喜  ')
              .fontSize(11)
              .fontColor('#66758B')
              .letterSpacing(0.5)
            Text('✦')
              .fontSize(12)
              .fontColor('#526078')
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 32, bottom: 8 })
        }
        .width('100%')
        .constraintSize({ maxWidth: 560 })
        .padding({ left: 24, right: 24, top: 20, bottom: 24 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0B1020')
  }
}
