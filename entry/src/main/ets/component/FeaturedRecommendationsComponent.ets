import { FeaturedRecommendations, GoodsInfo, GoodsTag } from "../data/entity"
import { FeaturedRecommendDataSource } from "../data/FeaturedRecommendDataSource"
import { hilog } from "@kit.PerformanceAnalysisKit"
import { DOMAIN } from "../common/constants/LogConstants"
import { HOST } from "../local-config"
import { GoodsDetailsPageParam } from "../pages/GoodsDetailsPage"

@Component
export struct FeaturedRecommendationsComponent {
  @Require featuredDataSource: FeaturedRecommendDataSource
  @Consume navPathStack: NavPathStack

  build() {
    WaterFlow() {
      LazyForEach(this.featuredDataSource,
        (item: FeaturedRecommendations) => {
          FlowItem() {
            Column() {
              Image(item.goods && item.goods.mainImage ? `http://${HOST}${item.goods.mainImage.imagePath}` : null)
                .width("100%")
                .objectFit(ImageFit.Auto)
                .alt($r('app.media.image_off_b'))
              Column() {
                Text(item.goods ? item.goods.name : '')
                  .fontWeight(FontWeight.Medium)
                Text(item.introduction || '')
                  .fontSize(11)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .fontColor($r("app.color.font_sub"))
                if (item.goods && item.goods.goodsTag && item.goods.goodsTag.length > 0) {
                  Flex({ wrap: FlexWrap.Wrap }) {
                    ForEach(item.goods.goodsTag,
                      (tag: GoodsTag) => {
                        Text(tag.name)
                          .fontSize(10)
                          .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                          .border({
                            width: 1,
                            color: tag.color ? tag.color : "#999999",
                            radius: 4
                          })
                          .margin({ right: 4, bottom: 4 })
                      },
                      (tag: GoodsTag) => tag.id.toString()
                    )
                  }
                  .margin({ top: 4, bottom: 4 })
                }
                Blank().height(10)
                Row() {
                  if (item.goods && item.goods.startingPrice) {
                    Text(`￥${item.goods.startingPrice.toFixed(2)}`)
                      .fontWeight(FontWeight.Medium)
                    Text("起")
                      .fontSize(13)
                      .fontWeight(FontWeight.Medium)
                  } else if (item.goods && item.goods.discountedPrice) {
                    Text(`￥${item.goods.discountedPrice.toFixed(2)}`)
                      .fontWeight(FontWeight.Medium)
                    if (item.goods.price) {
                      Blank().width(2)
                      Text(`￥${item.goods.price.toFixed(2)}`)
                        .fontSize(14)
                        .fontColor($r("app.color.font_unimportant"))
                        .decoration({
                          type: TextDecorationType.LineThrough,
                          color: $r("app.color.font_unimportant")
                        })
                    }
                  } else if (item.goods && item.goods.price) {
                    Text(`￥${item.goods.price.toFixed(2)}`)
                      .fontWeight(FontWeight.Medium)
                  } else {
                    Text(`￥0.00`)
                      .fontWeight(FontWeight.Medium)
                  }
                  Blank().layoutWeight(1)
                }
                .alignItems(VerticalAlign.Bottom)
              }
              .alignItems(HorizontalAlign.Start)
              .backgroundColor("#f8f8f8")
              .width("100%")
              .padding(10)

            }
          }
          .backgroundColor($r("app.color.background"))
          .borderRadius(10)
          .onClick(() => {
            hilog.info(DOMAIN.PAGE, "HomeMain", `点击精选商品: id=${item.goods ? item.goods.id : 'N/A'}, name=${item.goods ? item.goods.name : 'N/A'}`)
            if (item.goods && item.goods.id != null && item.goods.id >= 0) {
              const pageParam: GoodsDetailsPageParam = {
                goodsId: item.goods.id
              }
              this.navPathStack.pushPathByName("GoodsDetails", pageParam)
            }
          })
        },
        (item: FeaturedRecommendations) => item.id != null ? item.id.toString() : Math.random().toString()
      )
    }
    .columnsTemplate("1fr 1fr")
    .columnsGap(10)
    .rowsGap(10)
    .enableScrollInteraction(false)
    .padding({bottom: 200})
  }
}