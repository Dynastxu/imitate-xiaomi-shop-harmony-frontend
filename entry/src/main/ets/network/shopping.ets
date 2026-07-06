import { HOST } from '../config'
import { GoodsImage, GoodsSpecification, GoodsSpecificationImage, Order, OrderItem, ShoppingCart } from '../data/entity'
import { SOFParam } from '../utils/interface'
import { NetworkFailResult } from './utils'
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
    HttpUtils.sendHttpRequest({
      url: `http://${HOST}/shoppingCart?username=${username}`,
      method: http.RequestMethod.GET,
      needAuth: true,
      onResponse: (res) => {
        const responseStr = res.result as string
        if (responseStr == null || responseStr === '' || responseStr === 'null') {
          hilog.info(DOMAIN.NETWORK, 'ShoppingCart', `获取购物车数据成功（空响应）`)
          if (param.onSuccess) {
            param.onSuccess([] as ShoppingCart[])
          }
        } else {
          try {
            const data = JSON.parse(responseStr) as ShoppingCart[]
            hilog.info(DOMAIN.NETWORK, 'ShoppingCart', `获取购物车数据成功`)
            if (param.onSuccess) {
              param.onSuccess(data)
            }
          } catch (e) {
            hilog.error(DOMAIN.NETWORK, 'ShoppingCart', `JSON 解析失败: ${String(e)}`)
            if (param.onFail) {
              param.onFail({ code: -200, msg: 'JSON parse error' })
            }
          }
        }
      },
      onError: (err) => {
        hilog.error(DOMAIN.NETWORK, 'ShoppingCart', `获取购物车数据失败: ${err.message}`)
        if (param.onFail) {
          param.onFail({ code: -1, msg: err.message })
        }
      }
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
  
  HttpUtils.sendHttpRequest({
    url: `http://${HOST}/goods/image/specification?goodsId=${param.goodsId}`,
    method: http.RequestMethod.GET,
    onResponse: (res) => {
      const result = res.result
      let specImages: GoodsSpecificationImage[] | null = null
      
      if (typeof result === 'string') {
        try {
          specImages = JSON.parse(result) as GoodsSpecificationImage[]
        } catch (e) {
          hilog.error(DOMAIN.NETWORK, 'ShoppingCart', `规格图片 JSON 解析失败: ${String(e)}`)
          if (param.onFail) {
            param.onFail(new Error('JSON parse error'))
          }
          return
        }
      } else {
        specImages = result as GoodsSpecificationImage[]
      }
      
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
    },
    onError: (err) => {
      hilog.error(DOMAIN.NETWORK, 'ShoppingCart', `获取规格图片失败: ${err.message}`)
      if (param.onFail) {
        param.onFail(err)
      }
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
    if (!specImage.specifications || specImage.specifications.length === 0) {
      continue
    }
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