import { HOST } from "../config"
import { GoodsImage, GoodsSpecification, GoodsSpecificationImage, ShoppingCart } from "../data/entity"
import { SOFParam } from "../utils/interface"
import { getDataFromWithAuth, NetworkFailResult } from "./utils"
import { http } from '@kit.NetworkKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { DOMAIN } from '../common/constants/LogConstants'

export function getShoppingCart(param: SOFParam<(value: ShoppingCart[]) => void, (failResult: NetworkFailResult) => void>) {
  const token: string = AppStorage.get('login_token') ?? ''
  const username: string = AppStorage.get('username') ?? ''
  if (token != '' && username != '') {
    getDataFromWithAuth<ShoppingCart[]>({
      url: `${HOST}/shoppingCart?username=${username}`,
      onSuccess: param.onSuccess,
      onFail: param.onFail
    })
  }
}

export interface GetSpecificationImageParam {
  goodsId: number
  specifications: GoodsSpecification[]
  onSuccess?: (image: GoodsImage | null) => void
  onFail?: (err: Error) => void
}

export function getSpecificationImage(param: GetSpecificationImageParam) {
  hilog.info(DOMAIN.NETWORK, 'ShoppingCart', `获取规格图片，商品ID: ${param.goodsId}`)
  
  http.createHttp().request(`${HOST}/goods/image/specification?goodsId=${param.goodsId}`, {
    method: http.RequestMethod.GET,
    expectDataType: http.HttpDataType.OBJECT
  }).then((data) => {
    const specImages: GoodsSpecificationImage[] = data.result as GoodsSpecificationImage[]
    hilog.info(DOMAIN.NETWORK, 'ShoppingCart', `获取规格图片成功，数量: ${specImages?.length || 0}`)

    if (specImages && specImages.length > 0) {
      const matchedImage = matchSpecificationImage(specImages, param.specifications)
      if (param.onSuccess) {
        param.onSuccess(matchedImage)
      }
    } else {
      if (param.onSuccess) {
        param.onSuccess(null)
      }
    }
  }).catch((err: Error) => {
    hilog.error(DOMAIN.NETWORK, 'ShoppingCart', `获取规格图片失败: ${err.message}`)
    if (param.onFail) {
      param.onFail(err)
    }
  })
}

function matchSpecificationImage(specImages: GoodsSpecificationImage[],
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