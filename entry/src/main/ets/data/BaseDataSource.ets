import { HttpUtils } from "../utils/HttpUtils"
import { http } from "@kit.NetworkKit"
import json from "@ohos.util.json"

export abstract class BaseDataSource<T> implements IDataSource {
  protected data: T[] = []
  protected listeners: DataChangeListener[] = []
  protected isLoadingData: boolean = false
  protected readonly abstract logTag: string
  protected readonly needAuth: boolean

  constructor(url: string | null, needAuth = false, onLoadOver?: () => void) {
    this.needAuth = needAuth
    if (url != null) this.getDataFrom(url, onLoadOver)
  }

  totalCount(): number {
    return this.data.length
  }

  getData(index: number): T {
    return this.data[index]
  }

  public getFullData(): T[] {
    return this.data
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener)
    if (pos >= 0) {
      this.listeners.splice(pos, 1)
    }
  }

  protected reloadDataFrom(url: string, onReloadOver?: () => void) {
    this.data = []
    this.getDataFrom(url, onReloadOver)
  }

  protected getDataFrom(url: string, onLoadOver?: () => void) {
    this.isLoadingData = true
    HttpUtils.sendHttpRequest({
      url,
      needAuth: this.needAuth,
      onEnd: () => {
        this.onLoadOver(onLoadOver)
      },
      onResponse: (res) => {
        if (res.responseCode == http.ResponseCode.OK) {
          this.data = json.parse(res.result as string) as T[]
        }
      }
    })
  }

  protected onLoadOver(onLoadOver?: () => void) {
    this.isLoadingData = false
    if (onLoadOver) {
      onLoadOver()
    }
    this.notifyDataRefresh()
  }

  protected notifyDataRefresh() {
    this.listeners.forEach(listener => {
      listener.onDataReloaded()
    })
  }

  getIsLoadingData(): boolean {
    return this.isLoadingData
  }
}