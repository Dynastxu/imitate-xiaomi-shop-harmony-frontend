import { HOST } from '../config'
import { BaseDataSource } from './BaseDataSource'
import { FeaturedRecommendations } from './entity'
import { HttpUtils } from '../utils/HttpUtils'
import { http } from '@kit.NetworkKit'
import json from '@ohos.util.json'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { DOMAIN } from '../common/constants/LogConstants'

export class FeaturedRecommendDataSource extends BaseDataSource<FeaturedRecommendations> {
  protected logTag: string = 'FeaturedRecommendDataSource'
  private currentPage: number = 0
  private pageSize: number = 10
  private seed: number = Date.now()
  private hasMore: boolean = true

  constructor() {
    super(null)
    this.loadFirstPage()
  }

  private loadFirstPage(): void {
    this.currentPage = 0
    this.data = []
    this.hasMore = true
    this.loadMore()
  }

  public loadMore(): void {
    if (this.isLoadingData || !this.hasMore) {
      return
    }
    const url = `${HOST}/goods/featured?page=${this.currentPage}&size=${this.pageSize}&seed=${this.seed}&random=true`
    this.isLoadingData = true
    HttpUtils.sendHttpRequest({
      url,
      needAuth: false,
      onEnd: () => {
        this.isLoadingData = false
        this.notifyDataRefresh()
      },
      onResponse: (res) => {
        if (res.responseCode == http.ResponseCode.OK) {
          try {
            const responseStr = res.result as string
            const parsedData = json.parse(responseStr)
            
            // 后端返回格式: { content: [...] }
            let newData: FeaturedRecommendations[] = []
            const dataObj = parsedData as Record<string, Object>
            if (dataObj && dataObj['content'] && Array.isArray(dataObj['content'])) {
              newData = dataObj['content'] as FeaturedRecommendations[]
            } else if (Array.isArray(parsedData)) {
              newData = parsedData as FeaturedRecommendations[]
            }
            
            hilog.debug(DOMAIN.NETWORK, this.logTag, `精选推荐数据条数: %{public}d`, newData.length)
            
            // 过滤掉无效的数据项
            const validData = newData.filter(item => item && item.goods)
            hilog.debug(DOMAIN.NETWORK, this.logTag, `精选推荐有效数据条数: %{public}d`, validData.length)
            
            this.data = this.data.concat(validData)
            if (newData.length < this.pageSize) {
              this.hasMore = false
            }
            this.currentPage++
          } catch (error) {
            hilog.error(DOMAIN.NETWORK, this.logTag, `解析精选推荐数据失败: %{public}s`, JSON.stringify(error))
            this.hasMore = false
          }
        }
      }
    })
  }

  public hasNextPage(): boolean {
    return this.hasMore
  }

  public getCurrentPage(): number {
    return this.currentPage
  }

  public setCurrentPage(page: number): void {
    this.currentPage = page
  }
}