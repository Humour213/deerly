import { C_RED_INK } from '../common/Data';

@Component
export struct AmberBtn {
  label: string = '';
  onTap: () => void = () => {};

  build() {
    Stack() {
      Text(this.label)
        .fontSize(15.5)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
    }
    .width('100%')
    .height(54)
    .borderRadius(16)
    .linearGradient({ angle: 135, colors: [['#FF6B84', 0], ['#FA2D48', 0.62], ['#E11D3A', 1]] })
    .shadow({ radius: 20, color: 'rgba(250,45,72,0.40)', offsetX: 0, offsetY: 10 })
    .onClick(() => this.onTap())
  }
}

@Component
export struct GhostBtn {
  label: string = '';
  onTap: () => void = () => {};

  build() {
    Stack() {
      Text(this.label)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
    }
    .width('100%')
    .height(52)
    .borderRadius(16)
    .backgroundColor('rgba(255,255,255,0.09)')
    .border({ width: 1, color: 'rgba(255,255,255,0.10)' })
    .onClick(() => this.onTap())
  }
}

@Component
export struct SheetHead {
  kicker: string = '';
  onClose: () => void = () => {};

  build() {
    Row() {
      Text(this.kicker)
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_RED_INK)
        .letterSpacing(1.1)
      Blank()
      Text('×')
        .fontSize(26)
        .fontWeight(FontWeight.Lighter)
        .fontColor('rgba(235,235,245,0.55)')
        .padding({ left: 18, right: 2 })
        .onClick(() => this.onClose())
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }
}

@Component
export struct Chip {
  label: string = '';
  on: boolean = false;
  onTap: () => void = () => {};

  build() {
    Text(this.label)
      .fontSize(12.5)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.on ? '#FFFFFF' : 'rgba(235,235,245,0.70)')
      .padding({ left: 13, right: 13, top: 9, bottom: 9 })
      .borderRadius(999)
      .backgroundColor(this.on ? 'rgba(250,45,72,0.24)' : 'rgba(255,255,255,0.08)')
      .border({ width: 1, color: this.on ? 'rgba(250,45,72,0.65)' : 'rgba(255,255,255,0.07)' })
      .onClick(() => this.onTap())
  }
}
