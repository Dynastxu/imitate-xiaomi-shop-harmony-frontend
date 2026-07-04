import { BaseDataSource } from './BaseDataSource'
import { GoodsInfo, Goods, GoodsTag } from './entity'
import { getDataFrom } from '../network/utils'
import { HOST } from '../config'
import hilog from '@ohos.hilog'
import { DOMAIN } from '../common/constants/LogConstants'

export class FeaturedRecommendDataSource extends BaseDataSource<GoodsInfo> {
  protected logTag: string = 'FeaturedRecommendDataSource'
  private uidCounter: number = 0
  protected dataSpanShot: GoodsInfo[] = []
  private pool: GoodsInfo[] = []    // 商品循环池：原始数据备份

  constructor() {
    super(null)
    this.loadFromBackend()
  }

  private loadFromBackend() {
    getDataFrom<Goods[]>({
      url: `http://${HOST}/goods/featured`,
      onSuccess: (goodsList: Goods[]) => {
        hilog.info(DOMAIN.NETWORK, "FeaturedRecommend", `获取到 ${goodsList?.length || 0} 个精选商品`)
        if (goodsList == null || goodsList.length === 0) {
          this.loadFallbackData()
          return
        }

        const validGoods = (goodsList || [])
          .filter((g) => g != null && g.mainImage != null && g.mainImage.imagePath != null) as Goods[]
        this.data = validGoods.map((g: Goods): GoodsInfo => {
          const tags: GoodsTag[] = (g.goodsTag && g.goodsTag.length > 0) ? g.goodsTag : []
          const tagName: string = tags.length > 0 ? tags[0].name : '精选推荐'
          const mainImg = g.mainImage!
          return {
            id: g.id,
            uid: `${this.uidCounter++}`,
            name: g.name,
            desc: tagName,
            image: `http://${HOST}${mainImg.imagePath}`,
            price: g.startingPrice != null ? g.startingPrice : (g.price != null ? g.price : 0),
            isStartingPrice: g.startingPrice != null,
            originalPrice: g.discountedPrice != null ? g.discountedPrice : undefined
          }
        })

        // 保存为循环池：深拷贝一份，避免和 data 共用引用
        // 保存为循环池：复制一份，避免和 data 共用引用
        this.pool = this.data.map((it) => {
          return {
            id: it.id,
            uid: `${this.uidCounter++}`,
            name: it.name,
            desc: it.desc,
            image: it.image,
            price: it.price,
            isStartingPrice: it.isStartingPrice,
            originalPrice: it.originalPrice
          }as GoodsInfo
        })

        hilog.info(DOMAIN.NETWORK, "FeaturedRecommend", `映射后 ${this.data.length} 个商品，循环池 ${this.pool.length} 个`)
        this.dataSpanShot = this.data
        this.notifyDataRefresh()
      },
      onFail: (err) => {
        hilog.error(DOMAIN.NETWORK, "FeaturedRecommend", `获取精选商品失败: ${JSON.stringify(err)}`)
        this.loadFallbackData()
      }
    })
  }

  private loadFallbackData() {
    hilog.info(DOMAIN.NETWORK, "FeaturedRecommend", "使用兜底假数据")
    const fakeData: GoodsInfo[] = [
      { id: 0, name: "Xiaomi 17 Max", desc: "至高享12期免息 >", image: $r("app.media.phone_xiaomi_17_max"), price: 9999, isStartingPrice: false },
      { id: 1, name: "Xiaomi 17T Pro", desc: "徕卡光学镜头", image: $r("app.media.phone_k90"), price: 4299, isStartingPrice: false },
      { id: 2, name: "Xiaomi 17", desc: "新品上市", image: $r("app.media.phone_note_15_series"), price: 3299, isStartingPrice: false },
      { id: 3, name: "Xiaomi MIX Flip 2", desc: "全能小折叠", image: $r("app.media.phone_redmi_17c"), price: 5999, isStartingPrice: false },
      { id: 4, name: "Xiaomi Civi 5 Pro", desc: "原生质感人像", image: $r("app.media.phone_turbo_5_max"), price: 2999, isStartingPrice: true },
      { id: 5, name: "Xiaomi Civi 4 Pro", desc: "徕卡光学", image: $r("app.media.phone_xiaomi_17_max"), price: 2499, isStartingPrice: true }
    ]
    this.data.push(...fakeData)
    this.data.forEach((item) => { item.uid = `${this.uidCounter++}` })
    this.pool = this.data.map((it) => {
      return {
        id: it.id,
        uid: `${this.uidCounter++}`,
        name: it.name,
        desc: it.desc,
        image: it.image,
        price: it.price,
        isStartingPrice: it.isStartingPrice,
        originalPrice: it.originalPrice
      }as GoodsInfo
    })

    this.dataSpanShot = this.data
    this.notifyDataRefresh()
  }

  /**
   * 滚动到底部时追加一批循环商品
   */
  loadMore(): void {
    if (this.pool.length === 0) {
      hilog.info(DOMAIN.NETWORK, "FeaturedRecommend", "循环池为空，暂不追加")
      return
    }
    // 从循环池里复制一份追加到 data，注意 uid 必须重新生成（LazyForEach 的 key）
    const nextBatch: GoodsInfo[] = this.pool.map((it) => {
      return {
        id: it.id,
        uid: `${this.uidCounter++}`,
        name: it.name,
        desc: it.desc,
        image: it.image,
        price: it.price,
        isStartingPrice: it.isStartingPrice,
        originalPrice: it.originalPrice
      }as GoodsInfo
    })

    this.data.push(...nextBatch)
    this.dataSpanShot = this.data
    hilog.info(DOMAIN.NETWORK, "FeaturedRecommend", `loadMore 追加 ${nextBatch.length} 个，当前共 ${this.data.length} 个`)
    this.notifyDataRefresh()
  }
}