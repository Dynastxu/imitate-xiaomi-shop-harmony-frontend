import { NavDestinationInner } from '../component/NavDestinationInner'
import { HOST } from '../config'
import { GoodsImage, GoodsSpecification, GoodsSpecificationImage, ShoppingCart } from '../data/entity'
import { getShoppingCart } from '../network/shopping_cart'
import { showToast } from '../utils/ui'
import { LoginPageParam } from './LoginPage'
import { http } from '@kit.NetworkKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { DOMAIN } from '../common/constants/LogConstants'

@Component
export struct ShoppingCartContent {
  @Consume navPathStack: NavPathStack
  @StorageProp('login_token') token: string = ''
  @StorageProp('username') username: string = ''
  @State shoppingCart: ShoppingCart[] = []
  @State itemSpecImages: (GoodsImage | null)[] = []

  aboutToAppear(): void {
    this.getShoppingCart()
  }

  @Builder
  mainContent() {
    Column() {
      ForEach(this.shoppingCart, (item: ShoppingCart, index: number) => {
        this.buildCartItem(item, index)
      })
    }
    .width('100%')
    .padding(10)
  }

  @Builder
  buildCartItem(item: ShoppingCart, index: number) {
    Row() {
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


        Row() {
          // 价格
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
        Text(`x${item.quantity}`)
          .fontSize(12)
          .fontColor($r('app.color.font_unimportant'))
          .position({ right: 0, bottom: 0 })
      }
      .layoutWeight(1)
      .padding({ left: 10 })
      .alignItems(HorizontalAlign.Start)
      .borderWidth(1)
      .constraintSize({ minHeight: 100 })
    }
    .width('100%')
    .padding(10)
    .backgroundColor($r('app.color.background'))
    .borderRadius(10)
    .margin({ bottom: 10 })
  }

  build() {
    NavDestinationInner({
      innerContent: () => {
        this.mainContent()
      },
      innerBackgroundColor: $r('app.color.background_dim')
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
            }
          }
          this.navPathStack.pushPathByName('Login', pageParam)
        }
      }
    })
  }

  private loadSpecificationImage(index: number, item: ShoppingCart) {
    if (!item.specifications || item.specifications.length === 0) {
      return
    }

    http.createHttp().request(`${HOST}/goods/image/specification?goodsId=${item.goods.id}`, {
      method: http.RequestMethod.GET,
      expectDataType: http.HttpDataType.OBJECT
    }).then((data) => {
      const specImages: GoodsSpecificationImage[] = data.result as GoodsSpecificationImage[]
      hilog.info(DOMAIN.PAGE, 'ShoppingCart', `获取规格图片成功，数量: ${specImages?.length || 0}`)

      if (specImages && specImages.length > 0) {
        const matchedImage = this.matchSpecificationImage(specImages, item.specifications)
        if (matchedImage) {
          this.itemSpecImages[index] = matchedImage
        }
      }
    }).catch((err: Error) => {
      hilog.error(DOMAIN.PAGE, 'ShoppingCart', `获取规格图片失败: ${err.message}`)
    })
  }

  private matchSpecificationImage(specImages: GoodsSpecificationImage[],
    specifications: GoodsSpecification[]): GoodsImage | null {
    for (const specImage of specImages) {
      const isMatch = specifications.every(selectedSpec => {
        return specImage.specifications.some(spec =>
        spec.name === selectedSpec.name && spec.value === selectedSpec.value
        )
      })

      if (isMatch) {
        return specImage.image
      }
    }
    return null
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
}

@Component
@Preview
struct ShoppingCartContentPreview {
  @Provide navPathStack: NavPathStack = new NavPathStack()

  build() {
    ShoppingCartContent()
  }
}