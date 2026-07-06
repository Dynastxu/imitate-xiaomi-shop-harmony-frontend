import { Callback } from '@kit.BasicServicesKit'

@Component
export struct NavDestinationInner {
  @BuilderParam topBar: () => void = this.slot
  @BuilderParam bottomBar: () => void = this.slot
  @BuilderParam innerContent: () => void = this.slot
  @BuilderParam maskLayer: () => void = this.defaultMaskLayer
  @State topSafeArea: Length = $r('app.integer.safe_area_top')
  @State innerBackgroundColor: ResourceColor = Color.Transparent
  @State topBarBackgroundColor: ResourceColor = Color.Transparent
  @State bottomBarBackgroundColor: ResourceColor = Color.Transparent
  @Prop enableInnerContentTopSafeArea: boolean = true
  @Prop enableInnerContentBottomSafeArea: boolean = true
  @Prop enableTopBarSafeArea: boolean = true
  @State private topBarHeight: Length = 0
  @State private bottomBarHeight: Length = 0
  @Prop showMaskLayer: boolean = false
  onReady: Callback<NavDestinationContext> = () => {
  }

  @Builder
  slot() {
  }

  @Builder
  defaultMaskLayer() {
    // 半透明遮罩
    Column()
      .width('100%')
      .height('100%')
      .backgroundColor('#33000000')
      .onClick(() => {
        this.showMaskLayer = false
      })

    Column() {
      Text('遮罩内容')
    }
    .width('100%')
    .height(100)
    .backgroundColor($r('app.color.background'))
    .borderRadius({ topLeft: 10, topRight: 10 })
    .padding({
      left: 20,
      right: 20,
      top: 20,
      bottom: 30
    })
    .position({ bottom: 0 })
  }

  build() {
    NavDestination() {
      Stack() {
        // 主内容
        Column() {
          if (this.enableInnerContentTopSafeArea) {
            Blank().height(this.topBarHeight)
          }
          this.innerContent()
          if (this.enableInnerContentBottomSafeArea) {
            Blank().height(this.bottomBarHeight)
          }
        }
        .width('100%')
        .height('100%')
        .backgroundColor(this.innerBackgroundColor)

        // 顶部栏
        Column() {
          if (this.enableTopBarSafeArea) {
            Blank().height(this.topSafeArea)
          }
          this.topBar()
        }
        .position({ top: 0 })
        .width('100%')
        .onAreaChange((_ov, nv) => {
          if (nv.height) {
            this.topBarHeight = nv.height
          }
        })
        .backgroundColor(this.topBarBackgroundColor)

        // 底部栏
        Column() {
          this.bottomBar()
        }
        .width('100%')
        .position({ bottom: 0 })
        .onAreaChange((_ov, nv) => {
          if (nv.height) {
            this.bottomBarHeight = nv.height
          }
        })
        .background(this.bottomBarBackgroundColor)

        if (this.showMaskLayer) {
          this.maskLayer()
        }
      }
      .height('100%')
      .width('100%')
    }
    .onReady(this.onReady)
    .hideTitleBar(true)
    .hideToolBar(true)
  }
}

@Component
@Preview
struct NavDestinationInnerPreview {
  @State showMaskLayer: boolean = false

  @Builder
  innerContent() {
    Text('内容')
  }

  @Builder
  topContent() {
    Column() {
      Text('顶部栏')
    }
    .width('100%')
    .backgroundColor($r('app.color.theme'))
  }

  @Builder
  bottomContent() {
    Column() {
      Text('底部栏')
    }
    .width('100%')
    .backgroundColor($r('app.color.theme'))
  }

  build() {
    NavDestinationInner({
      innerContent: this.innerContent,
      topBar: this.topContent,
      bottomBar: this.bottomContent,
      showMaskLayer: this.showMaskLayer,
      enableTopBarSafeArea: false
    })
  }
}

@Component
@Preview
struct NavDestinationInnerShowMaskLayerPreview {
  build() {
    NavDestinationInnerPreview({
      showMaskLayer: true
    })
  }
}