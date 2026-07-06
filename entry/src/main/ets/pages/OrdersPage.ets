import { NavDestinationInner } from '../component/NavDestinationInner'
import { FeaturedRecommendationsComponent } from '../component/FeaturedRecommendationsComponent'
import { Order, OrderItem, OrderState } from '../data/entity'
import { OrderDataSource } from '../data/OrderDataSource'
import { HOST } from '../config'
import { OrderDetailsPageParam } from './OrderDetailsPage'
import { FeaturedRecommendDataSource } from '../data/FeaturedRecommendDataSource'

export interface OrdersPageParam {
  filterKey?: string
}

interface FilterTabItem {
  key: string
  label: string
}

@Component
struct OrdersPage {
  @Consume navPathStack: NavPathStack
  @State @Watch('onFilterChange') private selectedFilter: string = 'ALL'
  @State private orderDataSource: OrderDataSource = new OrderDataSource(AppStorage.get('username') ?? '')
  @State private refreshKey: number = 0
  @State featuredDataSource: FeaturedRecommendDataSource = new FeaturedRecommendDataSource()


  private filterTabItems: FilterTabItem[] = [
    { key: 'ALL', label: '全部' },
    { key: OrderState.WaitingForPayment, label: '待付款' },
    { key: OrderState.NotYetShipped, label: '待发货' },
    { key: OrderState.InTransit, label: '运输中' },
    { key: OrderState.Delivered, label: '已送达' },
    { key: OrderState.Received, label: '已完成' },
    { key: OrderState.Canceled, label: '已取消' },
  ]

  onFilterChange(): void {
    this.refreshKey++
  }

  getOrderStateText(state: string): string {
    switch (state) {
      case OrderState.NotYetShipped:
        return '待发货'
      case OrderState.InTransit:
        return '运输中'
      case OrderState.Canceled:
        return '已取消'
      case OrderState.Delivered:
        return '已送达'
      case OrderState.Received:
        return '已完成'
      case OrderState.WaitingForPayment:
        return '待付款'
      default:
        return '未知状态'
    }
  }

  getOrderStateColor(state: string): ResourceColor {
    switch (state) {
      case OrderState.Canceled:
        return $r('app.color.font_unimportant')
      case OrderState.WaitingForPayment:
        return '#FF6B35'
      default:
        return $r('app.color.theme')
    }
  }

  @Builder
  topBar() {
    Row() {
      Image($r('app.media.chevron_left_b'))
        .width(24)
        .height(24)
        .onClick(() => {
          this.navPathStack.pop()
        })

      Text('我的订单')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .margin({ left: 10 })

      Blank()
    }
    .width('100%')
    .height(44)
    .padding({ left: 15, right: 15 })
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  filterTabs() {
    Scroll() {
      Row() {
        ForEach(this.filterTabItems, (tab: FilterTabItem) => {
          Text(tab.label)
            .fontSize(14)
            .fontColor(this.selectedFilter === tab.key ? $r('app.color.theme') : $r('app.color.font_sub'))
            .fontWeight(this.selectedFilter === tab.key ? FontWeight.Medium : FontWeight.Normal)
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .onClick(() => {
              this.selectedFilter = tab.key
            })
        })
      }
      .padding({ left: 10, right: 10 })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .backgroundColor($r('app.color.background'))
    .padding({ top: 5, bottom: 5 })
  }

  @Builder
  buildOrderItem(order: Order) {
    Column() {
      Row() {
        Text(`订单号：${order.id}`)
          .fontSize(13)
          .fontColor($r('app.color.font_sub'))

        Blank()

        Text(this.getOrderStateText(order.state))
          .fontSize(14)
          .fontColor(this.getOrderStateColor(order.state))
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 12, bottom: 8 })

      ForEach(order.goods, (item: OrderItem) => {
        Row() {
          if (item.goods.images && item.goods.images.length > 0) {
            Image(`http://${HOST}${item.goods.images[0].imagePath}`)
              .width(70)
              .height(70)
              .borderRadius(5)
              .objectFit(ImageFit.Cover)
          } else {
            Column()
              .width(70)
              .height(70)
              .borderRadius(5)
              .backgroundColor($r('app.color.background_dim'))
          }

          Column() {
            Text(item.goods.name)
              .fontSize(14)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')

            Row() {
              Text(`￥${item.goods.discountedPrice ? item.goods.discountedPrice : item.goods.price}`)
                .fontSize(14)
                .fontColor($r('app.color.theme'))

              Blank()

              Text(`x${item.quantity}`)
                .fontSize(13)
                .fontColor($r('app.color.font_sub'))
            }
            .width('100%')
            .margin({ top: 8 })
          }
          .layoutWeight(1)
          .padding({ left: 10 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding({ left: 15, right: 15, bottom: 10 })
      })

      Row() {
        Text(`共${order.goods.length}件商品  合计：`)
          .fontSize(13)
          .fontColor($r('app.color.font_sub'))

        Text(`￥${order.totalPrice ? order.totalPrice.toFixed(2) : '0.00'}`)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.theme'))
      }
      .width('100%')
      .justifyContent(FlexAlign.End)
      .padding({ left: 15, right: 15, top: 8, bottom: 12 })
    }
    .width('100%')
    .backgroundColor($r('app.color.background'))
    .borderRadius(8)
    .margin({ left: 10, right: 10, top: 5, bottom: 5 })
    .onClick(() => {
      let param: OrderDetailsPageParam = { orderId: order.id }
      this.navPathStack.pushPathByName('OrderDetails', param)
    })
  }

  @Builder
  mainContent() {
    Column() {
      this.filterTabs()

      Scroll() {
        Column() {
          LazyForEach(this.orderDataSource, (order: Order) => {
            if (this.selectedFilter === 'ALL' || order.state === this.selectedFilter) {
              this.buildOrderItem(order)
            }
          }, (order: Order) => `${this.refreshKey}_${order.id}`)

          Blank().height(300)

          Column() {
            Text('商品推荐')
            Blank().height(20)
            FeaturedRecommendationsComponent({
              featuredDataSource: this.featuredDataSource
            })
          }
          .width('100%')
        }
        .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .onReachEnd(() => {
        this.featuredDataSource.loadMore()
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_dim'))
  }

  build() {
    NavDestinationInner({
      innerContent: () => {
        this.mainContent()
      },
      topBar: () => {
        this.topBar()
      },
      onReady: (context: NavDestinationContext) => {
        const param = context.pathInfo.param as OrdersPageParam | null
        if (param && param.filterKey) {
          this.selectedFilter = param.filterKey
        }
      }
    })
  }
}

@Builder
export function OrdersPageBuilder() {
  OrdersPage()
}