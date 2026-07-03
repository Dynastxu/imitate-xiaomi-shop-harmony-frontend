import { getDataFrom } from "../network/utils"

export abstract class BaseDataSource<T> implements IDataSource {
  protected data: T[] = []
  protected listeners: DataChangeListener[] = []
  protected isLoadingData: boolean = false
  protected abstract logTag: string

  constructor(url: string | null, onLoadOver?: () => void) {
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
    getDataFrom<T[]>({
      url: url,
      onSuccess: (data) => {
        this.data = data
        this.onLoadOver(onLoadOver)
      },
      onFail: () => {
        this.onLoadOver(onLoadOver)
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