import { NavDestinationInner } from '../component/NavDestinationInner';
import { GoodsImage, GoodsSpecification, Order, OrderItem, OrderState, PaymentMethod } from '../data/entity';
import { HOST } from '../config';
import { getOrderById, getSpecificationImage } from '../network/shopping';
import { showToast } from '../utils/ui';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DOMAIN } from '../common/constants/LogConstants';

export interface OrderDetailsPageParam {
  orderId?: number,
  onPop?: () => void
}

@Component
struct OrderDetailsPage {
  @Consume navPathStack: NavPathStack
  @State pageParam?: OrderDetailsPageParam = undefined
  @State private order?: Order = undefined
  @State private isLoading: boolean = true
  @State private itemSpecImages: (GoodsImage | null)[] = []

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

  getOrderStateColor(state: string): Resource {
    switch (state) {
      case OrderState.Canceled:
        return $r('app.color.font_unimportant')
      case OrderState.Delivered:
        return $r('app.color.theme')
      default:
        return $r('app.color.theme')
    }
  }

  getPaymentMethodText(method: string | null): string {
    if (method === null) {
      return '未支付'
    }
    switch (method) {
      case PaymentMethod.Alipay:
        return '支付宝'
      case PaymentMethod.WechatPay:
        return '微信支付'
      case PaymentMethod.DebitCard:
        return '借记卡'
      case PaymentMethod.CreditCard:
        return '信用卡'
      default:
        return '未知'
    }
  }

  getSpecificationsText(specifications: GoodsSpecification[]): string {
    if (!specifications || specifications.length === 0) {
      return ''
    }
    return specifications.map(s => s.value).join(' ')
  }

  getItemImage(item: OrderItem, index: number): string | null {
    if (this.itemSpecImages[index]) {
      return `http://${HOST}${this.itemSpecImages[index]!.imagePath}`
    }
    if (item.goods.images && item.goods.images.length > 0) {
      return `http://${HOST}${item.goods.images[0].imagePath}`
    }
    return null
  }

  loadSpecificationImage(index: number, item: OrderItem) {
    if (!item.specifications || item.specifications.length === 0) {
      return
    }

    getSpecificationImage({
      goodsId: item.goods.id,
      specifications: item.specifications,
      onSuccess: (image: GoodsImage | null) => {
        if (image) {
          this.itemSpecImages[index] = image
        }
      }
    })
  }

  fetchOrderDetail() {
    if (!this.pageParam || !this.pageParam.orderId) {
      hilog.error(DOMAIN.PAGE, 'OrderDetails', '订单ID无效')
      showToast('订单ID无效', this.getUIContext())
      this.isLoading = false
      return
    }

    hilog.info(DOMAIN.PAGE, 'OrderDetails', `获取订单详情，订单ID: ${this.pageParam.orderId}`)

    getOrderById(this.pageParam.orderId, (order: Order) => {
      hilog.info(DOMAIN.PAGE, 'OrderDetails', '获取订单详情成功')

      // let log: string = JSON.stringify(order)
      // hilog.debug(DOMAIN.NETWORK, 'shopping', log)

      // hilog.debug(DOMAIN.NETWORK, 'OrderDetails', `创建时间： ${order.createAt}`)

      this.order = order
      if (order.goods && order.goods.length > 0) {
        this.itemSpecImages = new Array(order.goods.length).fill(null)
        order.goods.forEach((item, index) => {
          this.loadSpecificationImage(index, item)
        })
      }
      this.isLoading = false
    }, () => {
      hilog.error(DOMAIN.PAGE, 'OrderDetails', '获取订单详情失败')
      showToast('获取订单详情失败', this.getUIContext())
      this.isLoading = false
    })
  }

  @Builder
  topBar() {
    Row() {
      Image($r('app.media.chevron_left'))
        .width(24)
        .height(24)
        .onClick(() => {
          this.navPathStack.pop()
          if (this.pageParam && this.pageParam.onPop) {
            this.pageParam.onPop()
          }
        })

      Text('订单详情')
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
  orderStatusSection() {
    if (this.order) {

      Column() {
        Text(this.getOrderStateText(this.order.state))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getOrderStateColor(this.order.state))

        if (this.order.state === OrderState.WaitingForPayment) {
          Text('请尽快完成支付，超时订单将自动取消')
            .fontSize(13)
            .fontColor($r('app.color.font_sub'))
            .margin({ top: 8 })
        } else if (this.order.state === OrderState.NotYetShipped) {
          Text('商家正在准备您的商品')
            .fontSize(13)
            .fontColor($r('app.color.font_sub'))
            .margin({ top: 8 })
        } else if (this.order.state === OrderState.InTransit) {
          Text('您的包裹正在运输中')
            .fontSize(13)
            .fontColor($r('app.color.font_sub'))
            .margin({ top: 8 })
        } else if (this.order.state === OrderState.Delivered) {
          Text('订单已完成，感谢您的购买')
            .fontSize(13)
            .fontColor($r('app.color.font_sub'))
            .margin({ top: 8 })
        }
      }
      .width('100%')
      .padding(20)
      .backgroundColor($r('app.color.background'))
      .margin({ top: 10 })
    }
  }

  @Builder
  recipientInfoSection() {
    if (this.order) {


      Column() {
        Row() {
          Text('收货信息')
            .fontSize(14)
            .fontColor($r('app.color.font_sub'))
            .width('100%')
            .padding({ left: 15, top: 15, bottom: 10 })
        }

        Column() {
          Row() {
            Text('收货地址')
              .fontSize(14)
              .fontColor($r('app.color.font_sub'))
              .width(80)

            Text(this.order.address)
              .fontSize(14)
              .layoutWeight(1)
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })

          Row() {
            Text('联系电话')
              .fontSize(14)
              .fontColor($r('app.color.font_sub'))
              .width(80)

            Text(this.order.phone)
              .fontSize(14)
              .layoutWeight(1)
          }
          .width('100%')
          .padding({ bottom: 15 })
        }
        .padding({ left: 15, right: 15 })
      }
      .width('100%')
      .backgroundColor($r('app.color.background'))
      .margin({ top: 10 })
    }
  }

  @Builder
  orderItemsSection() {
    if (this.order && this.order.goods) {


      Column() {
        Row() {
          Text('商品清单')
            .fontSize(14)
            .fontColor($r('app.color.font_sub'))
            .width('100%')
            .padding({ left: 15, top: 15, bottom: 10 })
        }

        ForEach(this.order.goods, (item: OrderItem, index: number) => {
          this.buildOrderItem(item, index)
        }, (item: OrderItem, index: number) => `${item.goods.id}_${index}`)
      }
      .width('100%')
      .backgroundColor($r('app.color.background'))
      .margin({ top: 10 })
    }
  }

  @Builder
  buildOrderItem(item: OrderItem, index: number) {
    Row() {
      Image(this.getItemImage(item, index))
        .width(80)
        .height(80)
        .borderRadius(5)
        .objectFit(ImageFit.Cover)
        .backgroundColor($r('app.color.background_dim'))

      Column() {
        Text(item.goods.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        if (item.specifications && item.specifications.length > 0) {
          Text(this.getSpecificationsText(item.specifications))
            .fontSize(12)
            .fontColor($r('app.color.font_unimportant'))
            .margin({ top: 5 })
            .width('100%')
        }

        Row() {
          Text(`￥${item.goods.discountedPrice ? item.goods.discountedPrice : item.goods.price}`)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.theme'))

          Blank()

          Text(`x${item.quantity}`)
            .fontSize(14)
            .fontColor($r('app.color.font_sub'))
        }
        .width('100%')
        .margin({ top: 10 })
        .alignItems(VerticalAlign.Bottom)
      }
      .layoutWeight(1)
      .padding({ left: 10 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(15)
    .borderWidth({ bottom: index < this.order!.goods.length - 1 ? 1 : 0 })
    .borderColor($r('app.color.background_dim'))
  }

  @Builder
  remarkSection() {
    if (this.order && this.order.customerRemark) {

      Column() {
        Row() {
          Text('订单备注')
            .fontSize(14)
            .fontColor($r('app.color.font_sub'))
            .width('100%')
            .padding({ left: 15, top: 15, bottom: 10 })
        }

        Row() {
          Text(this.order.customerRemark)
            .fontSize(14)
            .width('100%')
            .padding({ left: 15, bottom: 15 })
        }
      }
      .width('100%')
      .backgroundColor($r('app.color.background'))
      .margin({ top: 10 })
    }
  }

  @Builder
  priceDetailSection() {
    if (this.order) {

      Column() {
        Row() {
          Text('费用明细')
            .fontSize(14)
            .fontColor($r('app.color.font_sub'))
            .width('100%')
            .padding({ left: 15, top: 15, bottom: 10 })
        }

        Column() {
          Row() {
            Text('商品总价')
              .fontSize(14)
              .layoutWeight(1)

            Text(`￥${this.order.totalPrice ? this.order.totalPrice.toFixed(2) : '0.00'}`)
              .fontSize(14)
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })

          Row() {
            Text('运费')
              .fontSize(14)
              .layoutWeight(1)

            Text('￥0.00')
              .fontSize(14)
              .fontColor($r('app.color.theme'))
          }
          .width('100%')
          .padding({ bottom: 10 })

          Row() {
            Text('实付')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .layoutWeight(1)

            Text(`￥${this.order.actualPayment ? this.order.actualPayment.toFixed(2) : '0.00'}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.theme'))
          }
          .width('100%')
          .padding({ bottom: 10 })

          Row() {
            Text('支付方式')
              .fontSize(14)
              .layoutWeight(1)

            Text(this.getPaymentMethodText(this.order.paymentMethod))
              .fontSize(14)
          }
          .width('100%')
          .padding({ bottom: 15 })
        }
        .padding({ left: 15, right: 15 })
      }
      .width('100%')
      .backgroundColor($r('app.color.background'))
      .margin({ top: 10 })
    }
  }

  @Builder
  orderInfoSection() {
    if (this.order) {

      Column() {
        Row() {
          Text('订单信息')
            .fontSize(14)
            .fontColor($r('app.color.font_sub'))
            .width('100%')
            .padding({ left: 15, top: 15, bottom: 10 })
        }

        Column() {
          Row() {
            Text('订单编号')
              .fontSize(14)
              .fontColor($r('app.color.font_sub'))
              .width(80)

            Text(`${this.order.id}`)
              .fontSize(14)
              .layoutWeight(1)
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })

          Row() {
            Text('创建时间')
              .fontSize(14)
              .fontColor($r('app.color.font_sub'))
              .width(80)

            Text(this.order.createdAt)
              .fontSize(14)
              .layoutWeight(1)
          }
          .width('100%')
          .padding({ bottom: 10 })

          if (this.order.paidAt) {
            Row() {
              Text('付款时间')
                .fontSize(14)
                .fontColor($r('app.color.font_sub'))
                .width(80)

              Text(this.order.paidAt)
                .fontSize(14)
                .layoutWeight(1)
            }
            .width('100%')
            .padding({ bottom: 10 })
          }

          if (this.order.finishedAt) {
            Row() {
              Text('完成时间')
                .fontSize(14)
                .fontColor($r('app.color.font_sub'))
                .width(80)

              Text(this.order.finishedAt)
                .fontSize(14)
                .layoutWeight(1)
            }
            .width('100%')
            .padding({ bottom: 15 })
          }
        }
        .padding({ left: 15, right: 15 })
      }
      .width('100%')
      .backgroundColor($r('app.color.background'))
      .margin({ top: 10 })
    }
  }

  @Builder
  mainContent() {
    if (this.isLoading) {
      Column() {
        LoadingProgress()
          .width(40)
          .height(40)
          .color($r('app.color.theme'))
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    } else if (!this.order) {
      Column() {
        Text('订单不存在')
          .fontSize(16)
          .fontColor($r('app.color.font_unimportant'))
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    } else {
      Scroll() {
        Column() {
          this.orderStatusSection()
          this.recipientInfoSection()
          this.orderItemsSection()
          this.remarkSection()
          this.priceDetailSection()
          this.orderInfoSection()

          Blank().height(20)
        }
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background_dim'))
    }
  }

  build() {
    NavDestinationInner({
      innerContent: () => {
        this.mainContent()
      },
      topBar: () => {
        this.topBar()
      },
      onReady: (ctx) => {
        if (ctx.pathInfo.param) {
          this.pageParam = ctx.pathInfo.param as OrderDetailsPageParam
        }
        this.fetchOrderDetail()
      },
      enableInnerContentTopSafeArea: false
    })
  }
}

@Builder
export function OrderDetailsPageBuilder() {
  OrderDetailsPage()
}