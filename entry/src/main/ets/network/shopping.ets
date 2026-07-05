import { HOST } from '../config'
import { GoodsImage, GoodsSpecification, GoodsSpecificationImage, Order, OrderItem, ShoppingCart } from '../data/entity'
import { SOFParam } from '../utils/interface'
import { getDataFromWithAuth, NetworkFailResult } from './utils'
import { http } from '@kit.NetworkKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { DOMAIN } from '../common/constants/LogConstants'
import { HttpUtils } from '../utils/HttpUtils'
import json from '@ohos.util.json'
import { AddOrderRequest } from './dto'

export function getShoppingCart(param: SOFParam<(value: ShoppingCart[]) => void, (failResult: NetworkFailResult) => void>) {
  const token: string = AppStorage.get('login_token') ?? ''
  const username: string = AppStorage.get('username') ?? ''
  if (token != '' && username != '') {
    getDataFromWithAuth<ShoppingCart[]>({
      url: `http://${HOST}/shoppingCart?username=${username}`,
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
  
  http.createHttp().request(`http://${HOST}/goods/image/specification?goodsId=${param.goodsId}`, {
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

export interface AddToCartRequest {
  username: string
  goodsId: number
  specifications: GoodsSpecification[]
  quantity: number
}

export function addToShoppingCart(goodsId: number, specification: GoodsSpecification[], quantity: number) {
  const username: string = AppStorage.get('username') ?? ''
  const token: string= AppStorage.get('login_token') ?? ''
  if (username === '' || token === '') {
    hilog.error(DOMAIN.NETWORK, 'ShoppingCart', '添加购物车失败：用户未登录')
    return
  }

  const url = `${HOST}/shoppingCart`
  const httpRequest = http.createHttp()

  const requestBody: AddToCartRequest = {
    username: username,
    goodsId: goodsId,
    specifications: specification,
    quantity: quantity
  }

  hilog.info(DOMAIN.NETWORK, 'ShoppingCart', `添加购物车，商品ID: ${goodsId}, 数量: ${quantity}`)

  httpRequest.request(url, {
    method: http.RequestMethod.POST,
    header: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ' + token
    },
    extraData: JSON.stringify(requestBody)
  }, (err: BusinessError, res: http.HttpResponse) => {
    httpRequest.destroy()

    if (err) {
      hilog.error(DOMAIN.NETWORK, 'ShoppingCart', `添加购物车失败: ${err.message}`)
    } else {
      if (res.responseCode === 200) {
        hilog.info(DOMAIN.NETWORK, 'ShoppingCart', '添加购物车成功')
      } else {
        hilog.error(DOMAIN.NETWORK, 'ShoppingCart', `添加购物车失败，状态码: ${res.responseCode}`)
      }
    }
  })
}

export function deleteShoppingCart(id: number, onFail = () => {}, onEnd = () => {}) {
  HttpUtils.sendHttpRequest({
    url: `${HOST}/shoppingCart/delete?id=${id}`,
    needAuth: true,
    onResponse: (res) => {
      if (res.responseCode == http.ResponseCode.OK) {
      } else {
        onFail()
      }
    },
    onError: () => {
      onFail()
    },
    onEnd
  })
}

export function submitOrder(address: string, recipient: string, phone: string, remark: string, orderItems: OrderItem[],
  onSuccess: (order: Order) => void = () => {
  }) {

  let username: string = AppStorage.get('username') ?? ''
  if (username == '') {
    return
  }
  let requestBody: AddOrderRequest = {
    username,
    address,
    recipient,
    phone,
    remark,
    orderItems
  }
  HttpUtils.sendHttpRequest({
    url: `${HOST}/order`,
    method: http.RequestMethod.POST,
    needAuth: true,
    data: json.stringify(requestBody),
    onResponse: (res) => {
      if (res.responseCode = http.ResponseCode.OK) {
        // hilog.debug(DOMAIN.NETWORK, 'shopping', `响应：${JSON.stringify(res.result)}`)
        let result: Order = json.parse(res.result as string) as Order
        if (result) {
          onSuccess(result)
        }
      }
    }
  })
}

export function getOrderById(orderId: number, onSuccess: (order: Order) => void = () => {}, onFail: () => void = () => {}) {
  HttpUtils.sendHttpRequest({
    url: `${HOST}/order/${orderId}`,
    needAuth: true,
    onResponse: (res) => {
      if (res.responseCode == http.ResponseCode.OK) {
        // hilog.debug(DOMAIN.NETWORK, 'shopping', `响应：${JSON.stringify(res.result)}`)
        let result: Order = json.parse(res.result as string) as Order
        // hilog.debug(DOMAIN.NETWORK, 'shopping', `创建时间： ${result.createAt}`)
        // let log: string = JSON.stringify(result)
        // hilog.debug(DOMAIN.NETWORK, 'shopping', log)
        if (result) {
          onSuccess(result)
        } else {
          onFail()
        }
      } else {
        onFail()
      }
    },
    onError: () => {
      onFail()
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