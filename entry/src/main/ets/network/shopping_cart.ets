import { HOST } from "../config"
import { ShoppingCart } from "../data/entity"
import { SOFParam } from "../utils/interface"
import { getDataFromWithAuth, NetworkFailResult } from "./utils"

export function getShoppingCart(param: SOFParam<(value: ShoppingCart[]) => void, (failResult: NetworkFailResult) => void>) {
  const token: string = AppStorage.get('login_token') ?? ''
  const username: string = AppStorage.get('username') ?? ''
  if (token != '' && username != '') {
    getDataFromWithAuth<ShoppingCart[]>({
      url: `${HOST}/shoppingCart?username=${username}`,
      onSuccess: param.onSuccess,
      onFail: param.onFail
    })
  }
}