import { NavDestinationInner } from '../component/NavDestinationInner';
import { GoodsImage, GoodsSpecification, OrderItem } from '../data/entity';
import { HOST } from '../config';
import { getSpecificationImage, submitOrder } from '../network/shopping';
import { showToast } from '../utils/ui';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DOMAIN } from '../common/constants/LogConstants';
import { OrderDetailsPageParam } from './OrderDetailsPage';

export interface ShoppingCartSettlementPageParam {
  orderItems?: OrderItem[],
  onPop?: () => void,
  onSuccess?: () => void
}

@Component
struct ShoppingCartSettlementPage {
  @Consume navPathStack: NavPathStack
  @State private pageParam?: ShoppingCartSettlementPageParam = undefined
  @State private orderItems: OrderItem[] = []
  @State private totalPrice: number = 0
  @State private goodsCount: number = 0
  @State private address: string = ''
  @State private recipient: string = ''
  @State private phone: string = ''
  @State private remark: string = ''
  @State private isSubmitting: boolean = false
  @State private itemSpecImages: (GoodsImage | null)[] = []

  calculateTotal(): void {
    let total = 0
    let count = 0
    this.orderItems.forEach(item => {
      const price = item.goods.discountedPrice ? item.goods.discountedPrice : item.goods.price ?? 0
      total += price * item.quantity
      count += item.quantity
    })
    this.totalPrice = total
    this.goodsCount = count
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

  @Builder
  addressSection() {
    Column() {
      Column() {
        Row() {
          Text('收货人')
            .fontSize(14)
            .width(80)
          
          TextInput({ text: this.recipient, placeholder: '请输入收货人姓名' })
            .layoutWeight(1)
            .fontSize(14)
            .backgroundColor(Color.Transparent)
            .onChange((value: string) => {
              this.recipient = value
            })
        }
        .width('100%')
        .padding({ top: 15, bottom: 10 })

        Row() {
          Text('联系电话')
            .fontSize(14)
            .width(80)
          
          TextInput({ text: this.phone, placeholder: '请输入联系电话' })
            .layoutWeight(1)
            .fontSize(14)
            .backgroundColor(Color.Transparent)
            .type(InputType.PhoneNumber)
            .onChange((value: string) => {
              this.phone = value
            })
        }
        .width('100%')
        .padding({ bottom: 10 })

        Row() {
          Text('收货地址')
            .fontSize(14)
            .width(80)
          
          TextInput({ text: this.address, placeholder: '请输入详细收货地址' })
            .layoutWeight(1)
            .fontSize(14)
            .backgroundColor(Color.Transparent)
            .onChange((value: string) => {
              this.address = value
            })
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

  @Builder
  orderItemsSection() {
    Column() {
      Text(`商品清单 (${this.goodsCount}件)`)
        .fontSize(14)
        .fontColor($r('app.color.font_sub'))
        .width('100%')
        .padding({ left: 15, top: 15, bottom: 10 })

      ForEach(this.orderItems, (item: OrderItem, index: number) => {
        this.buildOrderItem(item, index)
      }, (item: OrderItem, index: number) => `${item.goods.id}_${index}`)
    }
    .width('100%')
    .backgroundColor($r('app.color.background'))
    .margin({ top: 10 })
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
    .borderWidth({ bottom: index < this.orderItems.length - 1 ? 1 : 0 })
    .borderColor($r('app.color.background_dim'))
  }

  @Builder
  remarkSection() {
    Column() {
      Row() {
        Text('订单备注')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
        
        TextInput({ text: this.remark, placeholder: '选填，请先和商家协商一致' })
          .width('70%')
          .fontSize(14)
          .backgroundColor(Color.Transparent)
          .textAlign(TextAlign.End)
          .onChange((value: string) => {
            this.remark = value
          })
      }
      .width('100%')
      .padding(15)
    }
    .width('100%')
    .backgroundColor($r('app.color.background'))
    .margin({ top: 10 })
  }

  @Builder
  priceDetailSection() {
    Column() {
      Text('费用明细')
        .fontSize(14)
        .fontColor($r('app.color.font_sub'))
        .width('100%')
        .padding({ left: 15, top: 15, bottom: 10 })

      Column() {
        Row() {
          Text('商品总价')
            .fontSize(14)
            .layoutWeight(1)
          
          Text(`￥${this.totalPrice.toFixed(2)}`)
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
          Text('应付')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
          
          Text(`￥${this.totalPrice.toFixed(2)}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.theme'))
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

  @Builder
  mainContent() {
    Scroll() {
      Column() {
        this.addressSection()
        this.orderItemsSection()
        this.remarkSection()
        this.priceDetailSection()
        
        Blank().height(100)
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_dim'))
    .scrollBar(BarState.Off)
  }

  @Builder
  bottomContent() {
    Row() {
      Column() {
        Row() {
          Text('合计：')
            .fontSize(14)
          
          Text(`￥${this.totalPrice.toFixed(2)}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.theme'))
        }
        .alignItems(VerticalAlign.Bottom)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.End)

      Button('提交订单')
        .backgroundColor(this.isSubmitting ? $r('app.color.font_unimportant') : $r('app.color.theme'))
        .width('40%')
        .height(45)
        .enabled(!this.isSubmitting)
        .onClick(() => {
          this.onSubmitOrder()
        })
    }
    .width('100%')
    .padding(15)
    .backgroundColor($r('app.color.background'))
  }

  private onSubmitOrder(): void {
    if (this.orderItems.length === 0) {
      showToast('订单商品不能为空', this.getUIContext())
      return
    }

    if (!this.recipient || !this.phone || !this.address) {
      showToast('请填写完整的收货信息', this.getUIContext())
      return
    }

    this.isSubmitting = true
    
    hilog.info(DOMAIN.PAGE, 'ShoppingCartSettlement', '开始提交订单')
    
    submitOrder(
      this.address,
      this.recipient,
      this.phone,
      this.remark,
      this.orderItems,
      (order) => {
        showToast('订单提交成功', this.getUIContext())
        hilog.debug(DOMAIN.PAGE, 'ShoppingCartSettlement', `订单提交成功，订单ID: ${order.id}`)
        this.isSubmitting = false

        if (this.pageParam && this.pageParam.onSuccess) {
          this.pageParam.onSuccess()
        }

        let pageParam: OrderDetailsPageParam = {
          orderId: order.id,
          onPop: () => {
            this.navPathStack.pop()
            if (this.pageParam && this.pageParam.onPop) {
              this.pageParam.onPop()
            }
          }
        }
        this.navPathStack.pushPathByName('OrderDetails', pageParam)
      }
    )
  }

  @Builder
  topBar() {
    Row() {
      Image($r('app.media.chevron_left_b'))
        .width(24)
        .height(24)
        .onClick(() => {
          this.navPathStack.pop()
          if (this.pageParam && this.pageParam.onPop) {
            this.pageParam.onPop()
          }
        })
      Blank()
    }
    .width('100%')
    .height(44)
    .padding({ left: 15, right: 15 })
  }

  build() {
    NavDestinationInner({
      innerContent: () => {
        this.mainContent()
      },
      bottomBar: () => {
        this.bottomContent()
      },
      topBar: () => {
        this.topBar()
      },
      onReady: (context) => {
        if (context.pathInfo.param) {
          this.pageParam = context.pathInfo.param as ShoppingCartSettlementPageParam
        }
        if (this.pageParam && this.pageParam.orderItems) {
          this.orderItems = this.pageParam.orderItems
          this.itemSpecImages = new Array(this.pageParam.orderItems.length).fill(null)
          this.pageParam.orderItems.forEach((item, index) => {
            this.loadSpecificationImage(index, item)
          })
          this.calculateTotal()
        }
      }
    })
  }
}

@Builder
export function ShoppingCartSettlementPageBuilder() {
  ShoppingCartSettlementPage()
}