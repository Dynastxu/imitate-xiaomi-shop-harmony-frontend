import { HOST } from '../config'
import { BaseDataSource } from './BaseDataSource'
import { FeaturedRecommendations } from './entity'

export class FeaturedRecommendDataSource extends BaseDataSource<FeaturedRecommendations> {
  protected logTag: string = 'FeaturedRecommendDataSource'

  constructor() {
    super(`${HOST}/goods/featured`)
  }
}