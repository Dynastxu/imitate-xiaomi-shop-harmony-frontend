import { getDataFromWithAuth } from "../network/utils";
import { BaseDataSource } from "./BaseDataSource";

export abstract class BaseDataSourceAuthRequired<T> extends BaseDataSource<T> {

  protected getDataFrom(url: string, onLoadOver?: () => void) {
    this.isLoadingData = true
    getDataFromWithAuth<T[]>({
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
}