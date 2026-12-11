@Entry
@Component
struct Index {
  build() {
    Column() {
      Text('测试运行中')
        .fontSize(20)
        .fontColor('#FFFFFF')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#0B1020')
  }
}
