/**
 * 桌面卡片 UI（2*2）：一键打开记录面板。
 * 点击后通过 router 动作拉起 EntryAbility，并带 openRecord=1。
 */
@Entry
@Component
struct RecordForm {
  @LocalStorageProp('title') title: string = '鹿了吗';
  @LocalStorageProp('desc') desc: string = '记录这次起飞';

  build() {
    Column() {
      Row() {
        Text('鹿了吗')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('rgba(255,255,255,0.72)')
        Blank()
        Text('起飞')
          .fontSize(11)
          .fontColor('rgba(255,255,255,0.38)')
      }
      .width('100%')

      Blank()

      Text('记录这次起飞')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .width('100%')
        .margin({ bottom: 8 })

      Button('记一笔')
        .width('100%')
        .height(36)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor('#FF375F')
        .borderRadius(18)
        .onClick(() => {
          postCardAction('router', {
            abilityName: 'EntryAbility',
            params: {
              openRecord: '1'
            }
          });
        })
    }
    .width('100%')
    .height('100%')
    .padding(14)
    .borderRadius(18)
    .backgroundColor('#1C1C1E')
    .onClick(() => {
      postCardAction('router', {
        abilityName: 'EntryAbility',
        params: {
          openRecord: '1'
        }
      });
    })
  }
}
