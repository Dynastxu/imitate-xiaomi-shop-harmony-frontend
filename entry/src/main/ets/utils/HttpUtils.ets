import { http } from '@kit.NetworkKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { DOMAIN } from '../common/constants/LogConstants'

export interface HttpRequestParam {
  url: string
  method?: http.RequestMethod
  data?: string
  needAuth?: boolean
  onResponse?: (res: http.HttpResponse) => void
  onError?: (err: BusinessError) => void
  onEnd?: () => void
}

export class HttpUtils {
  public static sendHttpRequest(param: HttpRequestParam) {
    const httpRequest = http.createHttp()
    const url = param.url
    const method = param.method ?? http.RequestMethod.GET
    const extraData = param.data ?? ''
    const needAuth = param.needAuth ?? false
    const onResponse = param.onResponse ?? (() => {
    })
    const onError = param.onError ?? (() => {
    })
    const onEnd = param.onEnd ?? (() => {
    })

    hilog.info(DOMAIN.NETWORK, 'HttpUtils', `向 ${url} 发送 ${method.toString()} 请求`)

    let header: Record<string, string> = {
      'Content-Type': 'application/json'
    }

    if (needAuth) {
      header['Authorization'] = 'Bearer ' + AppStorage.get('login_token')
    }

    httpRequest.request(
      url,
      { method, header, extraData },
      (err, res) => {
        if (err) {
          hilog.error(DOMAIN.NETWORK, 'HttpUtils', `从 ${url} 获取响应失败：${err.message}`)
          onError(err)
        } else {
          if (res.responseCode != http.ResponseCode.OK) {
            hilog.error(DOMAIN.NETWORK, 'HttpUtils', `从 ${url} 获取响应失败（${res.responseCode}）：\n${res.result.toString()}`)
          } else {
            hilog.info(DOMAIN.NETWORK, 'HttpUtils', `请求 ${url} 已完成`)
          }
          onResponse(res)
        }
        onEnd()
      }
    )
  }
}