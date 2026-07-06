import { NavDestinationInner } from '../component/NavDestinationInner'
import { isBlank } from '../utils/function'
import { OrderState } from '../data/entity'
import { OrdersPageParam } from './OrdersPage'
import { FeaturedRecommendationsComponent } from '../component/FeaturedRecommendationsComponent'
import { FeaturedRecommendDataSource } from '../data/FeaturedRecommendDataSource'

interface OrderQuickEntry {
  label: string
  icon: Resource
  filterKey?: string
  onClick?: () => void
}

@Component
export struct ProfileContent {
  @Consume navPathStack: NavPathStack
  @StorageProp('nickname') nickname?: string = AppStorage.get('nickname')
  @StorageProp('username') username?: string = AppStorage.get('username')
  @StorageProp('login_token') token?: string = AppStorage.get('login_token')
  @State showTopBar: boolean = false
  @State featuredDataSource: FeaturedRecommendDataSource = new FeaturedRecommendDataSource()
  private scrollOffset: number = 0

  private orderQuickEntries: OrderQuickEntry[] = [
    {
      label: '待付款',
      icon: $r('app.media.credit_card'),
      filterKey: OrderState.WaitingForPayment
    },
    {
      label: '待收货',
      icon: $r('app.media.truck'),
      filterKey: OrderState.InTransit
    },
    {
      label: '待评价',
      icon: $r('app.media.message_square_more')
    },
    {
      label: '退换/售后',
      icon: $r('app.media.circle_pound_sterling')
    },
    {
      label: '全部订单',
      icon: $r('app.media.clipboard_list')
    }
  ]

  private onOrderEntryClick(entry: OrderQuickEntry) {
    if (entry.filterKey) {
      const param: OrdersPageParam = { filterKey: entry.filterKey }
      this.navPathStack.pushPathByName('Orders', param)
    } else if (entry.label === '全部订单') {
      this.navPathStack.pushPathByName('Orders', null)
    }
  }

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
  topBar() {
    if (this.showTopBar) {
      Row() {
        Text(isBlank(this.token) ? '登录/注册' : isBlank(this.nickname) ? this.username : this.nickname)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
          .onClick(() => {
            if (this.token == '') {
              this.navPathStack.pushPathByName('Login', null)
            }
          })
        Image($r('app.media.settings'))
          .height(24)
          .width(24)
          .onClick(() => {
            this.onSettingBtnClick()
          })
      }
      .width('100%')
      .height(44)
      .padding({ left: 15, right: 15 })
    }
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
          ForEach(this.orderQuickEntries, (entry: OrderQuickEntry) => {
            this.imageButton(
              entry.icon,
              entry.label,
              () => {
                this.onOrderEntryClick(entry)
              }
            )
          })
        }
        .width('100%')
        .padding(20)
        .justifyContent(FlexAlign.SpaceAround)
        .backgroundColor($r('app.color.background'))
        .borderRadius(10)

        Column() {
          Text('精选好物')
            .width('100%')
            .textAlign(TextAlign.Start)
          Blank().height(10)
          FeaturedRecommendationsComponent({
            featuredDataSource: this.featuredDataSource
          })
        }
        .width('100%')

        Blank().height(300)
      }
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [[$r('app.color.theme_light'), 0], [$r('app.color.background_dim'), 0.2]]
      })
      .width('100%')
      .padding({ left: 10, right: 10, top: $r('app.integer.safe_area_top') })
    }
    .height('100%')
    .width('100%')
    .onDidScroll((_xo, yo) => {
      this.scrollOffset += yo
      this.showTopBar = this.scrollOffset > 50
    })
    .onReachEnd(() => {
      this.featuredDataSource.loadMore()
    })
  }

  build() {
    NavDestinationInner({
      innerContent: () => {
        this.mainContent()
      },
      topBar: () => {
        this.topBar()
      },
      topBarBackgroundColor: $r('app.color.theme_light'),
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