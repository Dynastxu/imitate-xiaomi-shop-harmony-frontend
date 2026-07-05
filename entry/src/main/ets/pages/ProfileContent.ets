import { NavDestinationInner } from '../component/NavDestinationInner'
import { isBlank } from '../utils/function'

@Component
export struct ProfileContent {
  @Consume navPathStack: NavPathStack
  @StorageProp('nickname') nickname?: string = AppStorage.get('nickname')
  @StorageProp('username') username?: string = AppStorage.get('username')
  @StorageProp('login_token') token?: string = AppStorage.get('login_token')

  private onSettingBtnClick() {
    this.navPathStack.pushPathByName('Settings', null)
  }

  @LocalBuilder
  imageButton(image: PixelMap | ResourceStr | DrawableDescriptor, name: string | Resource, onClick?: () => void) {
    Column() {
      Image(image)
        .objectFit(ImageFit.Auto)
        .width(30)
        .height(30)
      Text(name)
        .fontSize(10)
        .maxLines(1)
    }
    .alignItems(HorizontalAlign.Center)
    .width(50)
    .onClick(onClick)
  }

  @Builder
  mainContent() {
    Scroll() {
      Column({ space: 10 }) {
        Row() {
          Image($r('app.media.circle_user_round'))
            .width(50)
          Blank().width(5)
          Text(isBlank(this.token) ? '登录/注册 >' : isBlank(this.nickname) ? this.username : this.nickname)
            .layoutWeight(1)
            .height('100%')
            .onClick(() => {
              if (this.token == '') {
                this.navPathStack.pushPathByName('Login', null)
              }
            })
          Row() {
            Image($r('app.media.settings'))
              .height(20)
              .width(20)
              .margin(5)
              .onClick(() => {
                this.onSettingBtnClick()
              })
          }
          .position({ top: 0, right: 0})
        }
        .height(50)

        Row() {
          this.imageButton(
            $r('app.media.credit_card'),
            '全部订单',
            () => {
              this.navPathStack.pushPathByName('Orders', null)
            }
          )
        }
        .width('100%')
        .padding(20)
      }
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [[$r('app.color.theme_light'), 0], [$r('app.color.background'), 0.1]]
      })
      .height('100%')
      .width('100%')
      .padding({ left: 10, right: 10, top: $r('app.integer.safe_area_top') })
    }
    .height('100%')
    .width('100%')

  }

  build() {
    NavDestinationInner({
      innerContent: () => {
        this.mainContent()
      },
      enableInnerContentTopSafeArea: false
    })
  }
}

@Component
@Preview
struct ProfileContentPreview {
  @Provide navPathStack: NavPathStack = new NavPathStack()

  build() {
    ProfileContent()
  }
}