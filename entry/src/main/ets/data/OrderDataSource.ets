import { HOST } from "../config";
import { BaseDataSource } from "./BaseDataSource";
import { Order } from "./entity";

export class OrderDataSource extends BaseDataSource<Order> {
  protected logTag: string = 'OrderDataSource';

  constructor(username: string) {
    super(`${HOST}/order/user/${username}`, true)
  }
}