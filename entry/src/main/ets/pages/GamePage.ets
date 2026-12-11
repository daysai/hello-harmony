import { display } from '@kit.ArkUI';
import {
  MoveDirection,
  MoveResult,
  WIN_VALUE,
  createInitialBoard,
  moveBoard
} from '../common/Game2048';
import { isWideLayout, landscapeBoardSide, readVp } from '../common/WindowLayout';

@Entry
@Component
struct GamePage {
  @State board: number[][] = [];
  @State score: number = 0;
  @StorageLink('best2048') bestScore: number = 0;
  @State won: boolean = false;
  @State gameOver: boolean = false;
  @State showWinOverlay: boolean = false;
  @State showGameOver: boolean = false;
  @State boardScale: number = 1;
  @State scoreScale: number = 1;
  @State windowWidth: number = 0;
  @State windowHeight: number = 0;
  @State landscape: boolean = false;

  aboutToAppear(): void {
    this.syncFromDisplay();
    this.restart();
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
    if (width === this.windowWidth && height === this.windowHeight) {
      return;
    }
    this.windowWidth = width;
    this.windowHeight = height;
    this.landscape = isWideLayout(width, height);
  }

  private restart(): void {
    this.board = createInitialBoard();
    this.score = 0;
    this.won = false;
    this.gameOver = false;
    this.showWinOverlay = false;
    this.showGameOver = false;
    this.boardScale = 0.94;
    this.getUIContext().animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
      this.boardScale = 1;
    });
  }

  private continueGame(): void {
    this.showWinOverlay = false;
  }

  private pulseBoard(): void {
    this.boardScale = 0.985;
    this.getUIContext().animateTo({ duration: 130, curve: Curve.EaseOut }, () => {
      this.boardScale = 1;
    });
  }

  private pulseScore(): void {
    this.scoreScale = 1.09;
    this.getUIContext().animateTo({ duration: 150, curve: Curve.EaseOut }, () => {
      this.scoreScale = 1;
    });
  }

  private makeMove(direction: MoveDirection): void {
    if (this.showWinOverlay || this.showGameOver) {
      return;
    }
    const result: MoveResult = moveBoard(this.board, direction);
    if (!result.moved) {
      if (result.gameOver) {
        this.gameOver = true;
        this.showGameOver = true;
      }
      return;
    }

    this.board = result.board;
    this.score += result.gained;
    if (this.score > this.bestScore) {
      this.bestScore = this.score;
    }
    this.gameOver = result.gameOver;
    this.pulseBoard();
    if (result.gained > 0) {
      this.pulseScore();
    }
    if (result.won && !this.won) {
      this.won = true;
      this.showWinOverlay = true;
    }
    if (result.gameOver) {
      this.showGameOver = true;
    }
  }

  private tileBackground(value: number): string {
    if (value === 0) {
      return '#263246';
    }
    if (value === 2) {
      return '#EEE4DA';
    }
    if (value === 4) {
      return '#EDE0C8';
    }
    if (value === 8) {
      return '#F2B179';
    }
    if (value === 16) {
      return '#F59563';
    }
    if (value === 32) {
      return '#F67C5F';
    }
    if (value === 64) {
      return '#F65E3B';
    }
    if (value === 128) {
      return '#EDCF72';
    }
    if (value === 256) {
      return '#EDCC61';
    }
    if (value === 512) {
      return '#EDC850';
    }
    if (value === 1024) {
      return '#EDC53F';
    }
    if (value === 2048) {
      return '#EDC22E';
    }
    return '#3B4252';
  }

  private tileTextColor(value: number): string {
    return value <= 4 ? '#5C4B3B' : '#FFFFFF';
  }

  private tileFontSize(value: number): number {
    if (value >= 1000) {
      return 20;
    }
    if (value >= 100) {
      return 24;
    }
    return 29;
  }

  @Builder
  scoreCard() {
    Column({ space: 4 }) {
      Text('SCORE')
        .fontSize(10)
        .fontColor('#8E9CB2')
        .letterSpacing(1)
      Text(this.score.toString())
        .id('game-score-value')
        .fontSize(21)
        .fontWeight(FontWeight.Bold)
        .fontColor('#6EE7D4')
        .maxLines(1)
    }
    .id('game-score')
    .layoutWeight(1)
    .height(62)
    .justifyContent(FlexAlign.Center)
    .borderRadius(17)
    .backgroundColor('#152034')
    .border({ width: 1, color: '#1FFFFFFF' })
  }

  @Builder
  directionButton(label: string, direction: MoveDirection, buttonId: string) {
    Button() {
      Text(label)
        .fontSize(23)
        .fontColor('#D9E7F7')
    }
    .id(buttonId)
    .width(64)
    .height(48)
    .padding(0)
    .borderRadius(15)
    .backgroundColor('#1D2C42')
    .border({ width: 1, color: '#2AFFFFFF' })
    .onClick(() => {
      this.makeMove(direction);
    })
  }

  @Builder
  resultPanel(isWin: boolean) {
    Column() {
      Text(isWin ? '🏆' : '🧩')
        .fontSize(48)
      Text(isWin ? '2048 达成！' : '没有可以移动的方块了')
        .fontSize(23)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .margin({ top: 10 })
      Text(isWin ? '你合出了 2048，继续挑战更大的数字吧。' : `本局得分 ${this.score}，再开一局试试？`)
        .fontSize(13)
        .fontColor('#AEBDD2')
        .textAlign(TextAlign.Center)
        .lineHeight(21)
        .margin({ top: 8 })
        .padding({ left: 22, right: 22 })

      Button(isWin ? '继续挑战' : '再来一局')
        .id(isWin ? 'game-continue' : 'game-restart-over')
        .width('72%')
        .height(46)
        .margin({ top: 22 })
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#0B1524')
        .backgroundColor('#6EE7D4')
        .borderRadius(15)
        .onClick(() => {
          if (isWin) {
            this.continueGame();
          } else {
            this.restart();
          }
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#E60A1220')
    .borderRadius(22)
  }

  @Builder
  headerBar() {
    Row() {
      Button() {
        Text('←')
          .fontSize(22)
          .fontColor('#FFFFFF')
      }
      .id('game-back')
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
        Text('2048 方块')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
        Text('滑动棋盘，或者点下面的方向键')
          .fontSize(11)
          .fontColor('#8191A8')
          .margin({ top: 3 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 13 })

      Text('TARGET')
        .fontSize(9)
        .fontColor('#8E9CB2')
        .letterSpacing(1)
      Text(' ' + WIN_VALUE.toString())
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFD479')
    }
    .width('100%')
  }

  @Builder
  scoreRow() {
    Row({ space: 10 }) {
      this.scoreCard()
      Column() {
        Text('BEST')
          .fontSize(10)
          .fontColor('#8E9CB2')
          .letterSpacing(1)
        Text(this.bestScore.toString())
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFD479')
          .maxLines(1)
      }
      .layoutWeight(1)
      .height(62)
      .justifyContent(FlexAlign.Center)
      .borderRadius(17)
      .backgroundColor('#152034')
      .border({ width: 1, color: '#1FFFFFFF' })
      .scale({ x: this.scoreScale, y: this.scoreScale })
    }
    .width('100%')
    .margin({ top: 16 })
  }

  @Builder
  boardGrid() {
    Grid() {
      ForEach(this.board, (row: number[], rowIndex: number) => {
        ForEach(row, (value: number, colIndex: number) => {
          GridItem() {
            Stack({ alignContent: Alignment.Center }) {
              Text(value === 0 ? '' : value.toString())
                .id(`tile-${rowIndex}-${colIndex}`)
                .fontSize(this.tileFontSize(value))
                .fontWeight(FontWeight.Bold)
                .fontColor(this.tileTextColor(value))
            }
            .width('100%')
            .height('100%')
            .borderRadius(13)
            .backgroundColor(this.tileBackground(value))
            .scale({ x: value === 0 ? 0.92 : 1, y: value === 0 ? 0.92 : 1 })
            .animation({ duration: 140, curve: Curve.EaseOut })
          }
        }, (value: number, colIndex: number) => `${rowIndex}-${colIndex}-${value}`)
      }, (row: number[], rowIndex: number) => `${rowIndex}:${row.join(',')}`)
    }
    .width('100%')
    .aspectRatio(1)
    .columnsTemplate('1fr 1fr 1fr 1fr')
    .rowsTemplate('1fr 1fr 1fr 1fr')
    .columnsGap(8)
    .rowsGap(8)
    .padding(10)
    .backgroundColor('#0F1929')
    .borderRadius(22)
    .border({ width: 1, color: '#24FFFFFF' })
    .gesture(
      SwipeGesture({ direction: SwipeDirection.All, speed: 18 })
        .onAction((event: GestureEvent) => {
          if (Math.abs(event.offsetX) > Math.abs(event.offsetY)) {
            this.makeMove(event.offsetX > 0 ? MoveDirection.RIGHT : MoveDirection.LEFT);
          } else {
            this.makeMove(event.offsetY > 0 ? MoveDirection.DOWN : MoveDirection.UP);
          }
        })
    )
  }

  @Builder
  boardOverlay() {
    if (this.showWinOverlay) {
      this.resultPanel(true)
    } else if (this.showGameOver) {
      this.resultPanel(false)
    }
  }

  @Builder
  boardStack() {
    if (this.landscape) {
      Stack() {
        this.boardGrid()
        this.boardOverlay()
      }
      .width(landscapeBoardSide(this.windowWidth, this.windowHeight))
      .height(landscapeBoardSide(this.windowWidth, this.windowHeight))
      .scale({ x: this.boardScale, y: this.boardScale })
    } else {
      Stack() {
        this.boardGrid()
        this.boardOverlay()
      }
      .width('100%')
      .aspectRatio(1)
      .scale({ x: this.boardScale, y: this.boardScale })
      .margin({ top: 14 })
    }
  }

  @Builder
  directionPad() {
    Column({ space: 9 }) {
      this.directionButton('↑', MoveDirection.UP, 'game-up')
      Row({ space: 9 }) {
        this.directionButton('←', MoveDirection.LEFT, 'game-left')
        this.directionButton('↓', MoveDirection.DOWN, 'game-down')
        this.directionButton('→', MoveDirection.RIGHT, 'game-right')
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .margin({ top: 14 })
  }

  @Builder
  restartButton() {
    Button('重新开始')
      .id('game-restart')
      .width('100%')
      .height(46)
      .margin({ top: 14 })
      .fontSize(14)
      .fontColor('#CFE0F3')
      .backgroundColor('#162437')
      .borderRadius(15)
      .border({ width: 1, color: '#26FFFFFF' })
      .onClick(() => {
        this.restart();
      })
  }

  @Builder
  hintText() {
    Text('合并相同数字 · 每次移动都会出现一个新方块')
      .fontSize(10)
      .fontColor('#5F7088')
      .margin({ top: 10 })
  }

  @Builder
  portraitBody() {
    Column() {
      this.headerBar()
      this.scoreRow()
      this.boardStack()
      this.directionPad()
      this.restartButton()
      this.hintText()
    }
    .width('100%')
    .height('100%')
    .constraintSize({ maxWidth: 560 })
    .padding({ left: 20, right: 20, top: 14, bottom: 12 })
  }

  @Builder
  landscapeBody() {
    Row() {
      Column() {
        this.boardStack()
      }
      .width(landscapeBoardSide(this.windowWidth, this.windowHeight))
      .height('100%')
      .justifyContent(FlexAlign.Center)

      Column() {
        Scroll() {
          Column() {
            this.headerBar()
            this.scoreRow()
            this.directionPad()
            this.restartButton()
            this.hintText()
          }
          .width('100%')
          .padding({ left: 16 })
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
      }
      .layoutWeight(1)
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20, top: 14, bottom: 12 })
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 160,
          colors: [['#080E1C', 0.0], ['#111D31', 0.55], ['#09121F', 1.0]]
        })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

      Circle()
        .width(240)
        .height(240)
        .fill('#1F6EE7D4')
        .position({ x: '-14%', y: '-8%' })
      Circle()
        .width(180)
        .height(180)
        .fill('#14FFD479')
        .position({ x: '70%', y: '78%' })

      if (this.landscape) {
        this.landscapeBody()
      } else {
        this.portraitBody()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#080E1C')
    .onAreaChange((oldArea: Area, newArea: Area) => {
      this.onWindowArea(oldArea, newArea);
    })
  }
}
