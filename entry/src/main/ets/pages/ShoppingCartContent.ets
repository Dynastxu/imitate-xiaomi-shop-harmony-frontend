import { NavDestinationInner } from '../component/NavDestinationInner'
import { FeaturedRecommendationsComponent } from '../component/FeaturedRecommendationsComponent'
import { HOST } from '../config'
import { GoodsImage, GoodsSpecification, OrderItem, ShoppingCart } from '../data/entity'
import { addToShoppingCart, deleteShoppingCart, getShoppingCart, getSpecificationImage } from '../network/shopping'
import { showToast } from '../utils/ui'
import { LoginPageParam } from './LoginPage'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { DOMAIN } from '../common/constants/LogConstants'
import { ShoppingCartSettlementPageParam } from './ShoppingCartSettlementPage'
import { GoodsDetailsPageParam } from './GoodsDetailsPage'
import { FeaturedRecommendDataSource } from '../data/FeaturedRecommendDataSource'

@Component
export struct ShoppingCartContent {
  @Consume navPathStack: NavPathStack
  @Consume @Watch('onRefreshTriggerChange') shoppingCartRefreshTrigger: number
  @StorageProp('shoppingCartRefreshTrigger') @Watch('onStorageRefreshTriggerChange') storageRefreshTrigger: number = 0
  @StorageProp('login_token') token: string = ''
  @StorageProp('username') username: string = ''
  @State @Watch('onShoppingCartChange') shoppingCart: ShoppingCart[] = []
  @State shoppingCartQuantities: number[] = []
  @State itemSpecImages: (GoodsImage | null)[] = []
  @State isEditMode: boolean = false
  @State totalPrice: number = 0
  @State @Watch('onSelectionChange') selection: ShoppingCart[] = []
  @State editModeSelection: ShoppingCart[] = []
  @State isWaitingForLogin: boolean = false
  @State @Watch('checkInDeleting') inDeleting: number = 0
  @State featuredDataSource: FeaturedRecommendDataSource = new FeaturedRecommendDataSource()

  aboutToAppear(): void {
    this.getShoppingCart()
  }

  onStorageRefreshTriggerChange(): void {
    hilog.debug(DOMAIN.PAGE, 'ShoppingCartContent', 'AppStorage触发页面更新')
    this.getShoppingCart()
  }

  checkInDeleting() {
    if (this.inDeleting == 0) {
        this.getShoppingCart()
    }
  }

  onShoppingCartChange() {
    this.updateShoppingCartQuantities()
  }

  onRefreshTriggerChange(): void {
    hilog.debug(DOMAIN.PAGE, 'ShoppingCartContent', '触发页面更新')
    this.getShoppingCart()
  }

  onSelectionChange() {
    hilog.debug(DOMAIN.PAGE, 'ShoppingCartContent', `选中数量：${this.selection.length}`)
    this.updateTotalPrice()
  }

  updateTotalPrice() {
    let t = 0
    this.selection.forEach(v => {
      const price = v.goods.discountedPrice ? v.goods.discountedPrice : v.goods.price ?? 0
      t += price * v.quantity
    })
    this.totalPrice = t
  }

  isAllSelected(): boolean {
    return this.shoppingCart.length > 0 && this.selection.length === this.shoppingCart.length
  }

  toggleSelectAll(): void {
    if (this.isAllSelected()) {
      this.selection = []
    } else {
      this.selection = [...this.shoppingCart]
    }
  }

  isEditModeAllSelected(): boolean {
    return this.shoppingCart.length > 0 && this.editModeSelection.length === this.shoppingCart.length
  }

  toggleEditModeSelectAll(): void {
    if (this.isEditModeAllSelected()) {
      this.editModeSelection = []
    } else {
      this.editModeSelection = [...this.shoppingCart]
    }
  }

  @Builder
  mainContent() {
    Scroll() {
      Column() {
        ForEach(this.shoppingCart, (item: ShoppingCart, index: number) => {
          this.buildCartItem(item, index)
        })
        Blank().width(100)
        Column() {
          Text('精选推荐')
          Blank().height(20)
          FeaturedRecommendationsComponent({
            featuredDataSource: this.featuredDataSource
          })
        }
        .width('100%')
      }
      .width('100%')
      .padding(10)
    }
    .width('100%')
    .onReachEnd(() => {
      this.featuredDataSource.loadMore()
    })
  }

  @Builder
  buildCartItem(item: ShoppingCart, index: number) {
    Row() {
      if (this.isEditMode) {
        Checkbox()
          .select(this.editModeSelection.some(sc => sc.id == item.id))
          .onClick(() => {
            let isSelected = this.editModeSelection.some(sc => sc.id == item.id)
            if (!isSelected) {
              if (!this.editModeSelection.some(sc => sc.id == item.id)) {
                this.editModeSelection.push(item)
              }
            } else {
              this.editModeSelection = this.editModeSelection.filter(sc => sc.id != item.id)
            }
          })
      }
      else {
        Checkbox()
          .select(this.selection.some(sc => sc.id == item.id))
          .onClick(() => {
            let isSelected = this.selection.some(sc => sc.id == item.id)
            if (!isSelected) {
              if (!this.selection.some(sc => sc.id == item.id)) {
                this.selection.push(item)
              }
            } else {
              this.selection = this.selection.filter(sc => sc.id != item.id)
            }
          })
      }
      // 商品图片（优先显示规格图片）
      Image(this.getItemImage(item, index))
        .height(100)
        .width(100)
        .borderRadius(5)
        .objectFit(ImageFit.Cover)
        .backgroundColor($r('app.color.background_dim'))

      // 商品信息
      Column() {
        // 商品名称
        Text(item.goods.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        // 选中的规格
        if (item.specifications && item.specifications.length > 0) {
          Text(this.getSpecificationsText(item.specifications))
            .fontSize(12)
            .fontColor($r('app.color.font_unimportant'))
            .margin({ top: 5 })
            .width('100%')
        }


        // 价格
        Row() {
          Text('￥')
            .fontSize(12)
            .fontColor($r('app.color.theme'))
          Text(`${item.goods.discountedPrice ? item.goods.discountedPrice : item.goods.price}`)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.theme'))
        }
        .alignItems(VerticalAlign.Bottom)
        .width('100%')
        .margin({ top: 10 })
        .position({ left: 0, bottom: 0})

        // 数量
        Row() {
          Text('-')
            .onClick(() => {
              if (item.quantity <= 1) {
                return
              }
              // TODO 失败处理
              this.shoppingCart[index].quantity --
              this.updateTotalPrice()
              this.updateShoppingCartQuantities()
              addToShoppingCart(item.goods.id, item.specifications, -1)
              this.updateTotalPrice()
            })
            .margin({left: 5, right: 5})
          Text(`${this.shoppingCartQuantities[index]}`)
            .fontSize(12)
            .fontColor($r('app.color.font_unimportant'))
            .borderWidth(2)
            .borderColor($r('app.color.background_dim'))
            .padding({left: 5, right: 5})
          Text('+')
            .onClick(() => {
              this.shoppingCart[index].quantity ++
              this.updateTotalPrice()
              this.updateShoppingCartQuantities()
              addToShoppingCart(item.goods.id, item.specifications, 1)
              this.updateTotalPrice()
            })
            .margin({left: 5, right: 5})
        }
        .position({ right: 0, bottom: 0 })
        .borderRadius(10)
        .borderWidth(2)
        .borderColor($r('app.color.background_dim'))
      }
      .layoutWeight(1)
      .padding({ left: 10 })
      .alignItems(HorizontalAlign.Start)
      .constraintSize({ minHeight: 100 })
    }
    .width('100%')
    .padding(10)
    .backgroundColor($r('app.color.background'))
    .borderRadius(10)
    .margin({ bottom: 10 })
    .onClick(() => {
      const pageParam: GoodsDetailsPageParam = {
        goodsId: item.goods.id,
        onPop: () => {
          this.getShoppingCart()
        }
      }
      this.navPathStack.pushPathByName('GoodsDetails', pageParam)
    })
  }

  @Builder
  topContent() {
    Row() {
      Text('购物车')
        .fontWeight(FontWeight.Bold)
      Text(this.isEditMode ? '完成' : '编辑')
        .position({ bottom: 0, right: 0 })
        .fontSize(14)
        .onClick(() => {
          this.isEditMode = !this.isEditMode
        })
    }
    .width('100%')
    .padding(10)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  bottomContent() {
    Row() {
      Row() {
        if (this.isEditMode) {
          Checkbox()
            .select(this.isEditModeAllSelected())
            .onClick(() => {
              this.toggleEditModeSelectAll()
            })
        } else {
          Checkbox()
            .select(this.isAllSelected())
            .onClick(() => {
              this.toggleSelectAll()
            })
        }
        Text('全选')
          .fontWeight(FontWeight.Bold)
      }

      if (this.isEditMode) {
        Row() {
          Button(`删除${this.getTotalSelectedQuantity()}`)
            .backgroundColor($r('app.color.background'))
            .borderWidth(1)
            .borderColor($r('app.color.background_dim'))
            .fontColor($r('app.color.font_sub'))
            .onClick(() => {
              this.onDelBtnClick()
            })
        }
      } else {
        Row() {
          Text('合计：')
          Text('￥' + this.totalPrice.toFixed(2))
            .fontColor($r('app.color.theme'))
          Button('提交订单')
            .opacity(this.selection.length > 0 ? 1 : 0.5)
            .backgroundColor($r('app.color.theme'))
            .onClick(() => {
              this.onSubmitOrderBtnPress()
            })
        }
      }
    }
    .width('100%')
    .padding(10)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.background'))
  }

  private onSubmitOrderBtnPress() {
    if (this.selection.length <= 0) {
      return
    }
    let orderItems: OrderItem[] = []
    this.selection.forEach(sc => {
      orderItems.push({
        goods: sc.goods,
        specifications: sc.specifications,
        quantity: sc.quantity
      })
    })

    let pageParam: ShoppingCartSettlementPageParam = {
      orderItems,
      onPop: () => {
        this.getShoppingCart()
      },
      onSuccess: () => {
        this.selection.forEach(sc => {
          deleteShoppingCart(sc.id)
        })
        this.selection = []
        this.totalPrice = 0
        this.getShoppingCart()
      }
    }
    this.navPathStack.pushPathByName('ShoppingCartSettlement', pageParam)
  }

  build() {
    NavDestinationInner({
      innerContent: () => {
        this.mainContent()
      },
      innerBackgroundColor: $r('app.color.background_dim'),
      topBar: () => {
        this.topContent()
      },
      bottomBar: () => {
        this.bottomContent()
      }
    })
  }

  private getShoppingCart() {
    getShoppingCart({
      onSuccess: (v) => {
        this.shoppingCart = v
        this.itemSpecImages = new Array(v.length).fill(null)
        v.forEach((item, index) => {
          this.loadSpecificationImage(index, item)
        })
      },
      onFail: (err) => {
        if (err.code == 401) {
          showToast('身份验证已过期，请重新登录', this.getUIContext())
          let pageParam: LoginPageParam = {
            onLoginSuccessPop: () => {
              this.getShoppingCart()
              this.isWaitingForLogin = false
            }
          }
          if (!this.isWaitingForLogin) {
            this.navPathStack.pushPathByName('Login', pageParam)
          }
          this.isWaitingForLogin = true
        }
      }
    })
  }

  private loadSpecificationImage(index: number, item: ShoppingCart) {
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

  private getItemImage(item: ShoppingCart, index: number): string | null {
    if (this.itemSpecImages[index]) {
      return `http://${HOST}${this.itemSpecImages[index]!.imagePath}`
    }
    if (item.goods.images && item.goods.images.length > 0) {
      return `http://${HOST}${item.goods.images[0].imagePath}`
    }
    return null
  }

  private getSpecificationsText(specifications: GoodsSpecification[]): string {
    if (!specifications || specifications.length === 0) {
      return ''
    }
    return specifications.map(s => s.value).join(' ')
  }

  private getTotalSelectedQuantity(): number {
    let t = 0
    this.editModeSelection.forEach(sc => {
      t += sc.quantity
    })
    return t
  }

  private onDelBtnClick() {
    this.inDeleting = this.editModeSelection.length
    this.editModeSelection.forEach(sc => {
      deleteShoppingCart(sc.id, () => {
        // showToast('删除失败', this.getUIContext())
      }, () => {
        this.inDeleting --
      })
    })
    this.selection = []
    this.editModeSelection = []
  }

  private updateShoppingCartQuantities() {
    let t: number[] = []
    this.shoppingCart.forEach(sc => {
      t.push(sc.quantity)
    })
    this.shoppingCartQuantities = t
  }
}

@Component
@Preview
struct ShoppingCartContentPreview {
  @Provide navPathStack: NavPathStack = new NavPathStack()

  build() {
    ShoppingCartContent()
  }
}