import { hilog } from '@kit.PerformanceAnalysisKit'
import { http } from '@kit.NetworkKit'
import { SOFParam } from '../utils/interface'
import { DOMAIN } from '../common/constants/LogConstants'
import { AsyncCallback } from '@kit.BasicServicesKit'

export interface NetworkFailResult {
  code: number
  msg?: string
}

/**
 * @deprecated 已弃用
 */
export interface GetDataFromParam<T> extends SOFParam<(value: T) => void, (value: NetworkFailResult) => void> {
  url: string
  method?: http.RequestMethod
}

/**
 * @deprecated 已弃用
 */
function httpRequestCallBack<T>(httpRequest: http.HttpRequest, param: GetDataFromParam<T>): AsyncCallback<http.HttpResponse, void> {
  return (err: BusinessError, res: http.HttpResponse) => {
    httpRequest.destroy()
    if (res.responseCode == http.ResponseCode.OK) {
      let responseStr = res.result as string
      if (responseStr == null || responseStr === '' || responseStr === 'null') {
        hilog.info(DOMAIN.NETWORK, "Network", `获取数据成功（空响应）：${param.url}`)
        if (param.onSuccess) {
          param.onSuccess(null as T)
        }
      } else {
        try {
          let data = JSON.parse(responseStr) as T
          hilog.info(DOMAIN.NETWORK, "Network", `获取数据成功：${param.url}`)
          if (param.onSuccess) {
            param.onSuccess(data)
          }
        } catch (e) {
          hilog.error(DOMAIN.NETWORK, "Network", `JSON 解析失败: ${String(e)}`)
          if (param.onFail) {
            param.onFail({ code: -200, msg: "JSON parse error" })
          }
        }
      }
    } else { {
        hilog.error(DOMAIN.NETWORK, "Network", `获取数据失败（${res.responseCode}）：${param.url}`)
        if (param.onFail) {
          param.onFail({
            code: res.responseCode
          })
        }
      }
    }
  }
}

/**
 * 从指定 url 获取数据
 * @description 通过 `onSuccess` 回调获取数据
 * @param param 方法参数
 * @deprecated 使用 {@link HttpUtils#sendHttpRequest} 替代
 */
export function getDataFrom<T>(param: GetDataFromParam<T>) {
  hilog.info(DOMAIN.NETWORK, "Network", `从 ${param.url} 获取数据`)
  const httpRequest: http.HttpRequest = http.createHttp()
  const requestCallBack = httpRequestCallBack<T>(httpRequest, param)

  httpRequest.request(param.url, requestCallBack)
}

/**
 * 从指定 url 获取数据（身份验证）
 * @description 通过 `onSuccess` 回调获取数据
 * @param param 方法参数
 * @deprecated 使用 {@link HttpUtils#sendHttpRequest} 替代
 */
export function getDataFromWithAuth<T>(param: GetDataFromParam<T>) {
  hilog.info(DOMAIN.NETWORK, 'Network', `从 ${param.url} 获取数据`)
  const httpRequest: http.HttpRequest = http.createHttp()
  const requestCallBack = httpRequestCallBack<T>(httpRequest, param)

  httpRequest.request(
    param.url,
    {
      method: param.method ? param.method : http.RequestMethod.GET,
      header: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ' + AppStorage.get('login_token')
      }
    },
    requestCallBack
  )
}

