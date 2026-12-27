import { describe, it, expect, beforeEach, afterEach } from '@ohos/hypium';
import { register } from '../../../main/ets/network/register';
import { login, getNickname } from '../../../main/ets/network/login';
import { logout } from '../../../main/ets/network/logout';
import {
  getShoppingCart,
  getSpecificationImage,
  addToShoppingCart,
  deleteShoppingCart,
  submitOrder,
  getOrderById
} from '../../../main/ets/network/shopping';
import { NetworkFailResult } from '../../../main/ets/network/utils';
import { GoodsImage, GoodsSpecification, Order, OrderItem, ShoppingCart } from '../../../main/ets/data/entity';

function delay(ms: number): Promise<void> {
  return new Promise<void>((resolve: () => void) => {
    setTimeout(() => {
      resolve();
    }, ms);
  });
}

function uniqueUsername(prefix: string): string {
  const stamp = Date.now().toString();
  const suffix = Math.floor(Math.random() * 10000).toString();
  return prefix + '_' + stamp + '_' + suffix;
}

function registerAsync(username: string, password: string): Promise<string> {
  return new Promise<string>((resolve: (value: string) => void, reject: (reason: Error) => void) => {
    register({
      username: username,
      password: password,
      onSuccess: (msg: string) => resolve(msg),
      onFail: (msg: string) => reject(new Error(msg))
    });
  });
}

function loginAsync(username: string, password: string): Promise<string> {
  return new Promise<string>((resolve: (value: string) => void, reject: (reason: Error) => void) => {
    login({
      username: username,
      password: password,
      onSuccess: (msg: string) => resolve(msg),
      onFail: (msg: string) => reject(new Error(msg))
    });
  });
}

function getNicknameAsync(username: string, token: string): Promise<string> {
  return new Promise<string>((resolve: (value: string) => void, reject: (reason: Error) => void) => {
    getNickname({
      username: username,
      token: token,
      onSuccess: (nickname: string) => resolve(nickname),
      onFail: (msg: string) => reject(new Error(msg))
    });
  });
}

function getCartAsync(): Promise<ShoppingCart[]> {
  return new Promise<ShoppingCart[]>((resolve: (value: ShoppingCart[]) => void, reject: (reason: Error) => void) => {
    getShoppingCart({
      onSuccess: (value: ShoppingCart[]) => resolve(value),
      onFail: (failResult: NetworkFailResult) => reject(new Error(failResult.msg ?? ('购物车请求失败: ' + failResult.code)))
    });
  });
}

function getSpecificationImageAsync(goodsId: number, specifications: GoodsSpecification[]): Promise<GoodsImage | null> {
  return new Promise<GoodsImage | null>((resolve: (value: GoodsImage | null) => void, reject: (reason: Error) => void) => {
    getSpecificationImage({
      goodsId: goodsId,
      specifications: specifications,
      onSuccess: (image: GoodsImage | null) => resolve(image),
      onFail: (err: Error) => reject(err)
    });
  });
}

function updateCartUntil(expectNonEmpty: boolean, maxAttempts: number): Promise<ShoppingCart[]> {
  return new Promise<ShoppingCart[]>((resolve: (value: ShoppingCart[]) => void, reject: (reason: Error) => void) => {
    let attempts = 0;
    const poll = (): void => {
      getCartAsync().then((carts: ShoppingCart[]) => {
        attempts++;
        const ok = expectNonEmpty ? carts.length > 0 : carts.length === 0;
        if (ok) {
          resolve(carts);
          return;
        }
        if (attempts >= maxAttempts) {
          reject(new Error('轮询购物车超时，当前数量: ' + carts.length));
          return;
        }
        delay(250).then(() => poll());
      }).catch((err: Error) => reject(err));
    };
    delay(250).then(() => poll());
  });
}

function submitOrderAsync(cart: ShoppingCart, quantity: number): Promise<Order> {
  return new Promise<Order>((resolve: (value: Order) => void, reject: (reason: Error) => void) => {
    const item: OrderItem = {
      goods: cart.goods,
      specifications: cart.specifications,
      quantity: quantity
    };
    let settled = false;
    const timer = setTimeout(() => {
      if (!settled) {
        settled = true;
        reject(new Error('提交订单超时'));
      }
    }, 8000);
    submitOrder('江苏省南京市仙林区测试地址', '自动化测试收件人', '13800138000', '模拟器自动化测试', [item],
      (order: Order) => {
        if (!settled) {
          settled = true;
          clearTimeout(timer);
          resolve(order);
        }
      });
  });
}

function getOrderAsync(orderId: number): Promise<Order> {
  return new Promise<Order>((resolve: (value: Order) => void, reject: (reason: Error) => void) => {
    getOrderById(orderId, (order: Order) => resolve(order), () => reject(new Error('查询订单失败')));
  });
}

function deleteCartAsync(cartId: number): Promise<void> {
  return new Promise<void>((resolve: () => void, reject: (reason: Error) => void) => {
    deleteShoppingCart(cartId, () => reject(new Error('删除购物车失败')), () => resolve());
  });
}

function storedString(key: string): string {
  return AppStorage.get<string>(key) ?? '';
}

export default function networkFlowTest() {
  describe('设备端前端网络与状态集成测试', () => {
    beforeEach(() => {
      logout();
    });

    afterEach(() => {
      logout();
    });

    it('登录成功写入登录态并获取昵称', 0, async () => {
      const message = await loginAsync('ZhangSan', '123456');
      expect(message).assertEqual('登录成功');
      const token = storedString('login_token');
      expect(token.length > 0).assertTrue();
      expect(storedString('username')).assertEqual('ZhangSan');

      let nickname = storedString('nickname');
      for (let i = 0; i < 20 && nickname !== '法外狂徒'; i++) {
        await delay(100);
        nickname = storedString('nickname');
      }
      expect(nickname).assertEqual('法外狂徒');

      const queried = await getNicknameAsync('ZhangSan', token);
      expect(queried).assertEqual('法外狂徒');
    });

    it('登录失败返回错误提示且不写入令牌', 0, async () => {
      let failed = false;
      let message = '';
      try {
        await loginAsync('ZhangSan', 'wrong-password');
      } catch (e) {
        failed = true;
        message = (e as Error).message;
      }
      expect(failed).assertTrue();
      expect(message).assertEqual('用户名或密码错误');
      expect(storedString('login_token')).assertEqual('');
    });

    it('注册新用户后可登录', 0, async () => {
      const username = uniqueUsername('DevReg');
      const registerMessage = await registerAsync(username, 'abc123456');
      expect(registerMessage).assertEqual('注册成功');
      const loginMessage = await loginAsync(username, 'abc123456');
      expect(loginMessage).assertEqual('登录成功');
      expect(storedString('username')).assertEqual(username);
      expect(storedString('login_token').length > 0).assertTrue();
    });

    it('重复用户名注册被拒绝', 0, async () => {
      let failed = false;
      let message = '';
      try {
        await registerAsync('ZhangSan', '123456');
      } catch (e) {
        failed = true;
        message = (e as Error).message;
      }
      expect(failed).assertTrue();
      expect(message).assertEqual('用户名已存在');
    });

    it('不足六位密码注册被拒绝', 0, async () => {
      let failed = false;
      let message = '';
      try {
        await registerAsync(uniqueUsername('DevShort'), '12345');
      } catch (e) {
        failed = true;
        message = (e as Error).message;
      }
      expect(failed).assertTrue();
      expect(message).assertEqual('密码不能少于 6 位');
    });

    it('logout清空token用户名和昵称', 0, async () => {
      await loginAsync('ZhangSan', '123456');
      expect(storedString('login_token').length > 0).assertTrue();
      logout();
      expect(storedString('login_token')).assertEqual('');
      expect(storedString('username')).assertEqual('');
      expect(storedString('nickname')).assertEqual('');
    });

    it('登录后可获取购物车并按规格匹配规格图片', 0, async () => {
      await loginAsync('ZhangSan', '123456');
      const carts = await getCartAsync();
      expect(carts.length > 0).assertTrue();
      const first = carts[0];
      const image = await getSpecificationImageAsync(first.goods.id, first.specifications);
      expect(image !== null).assertTrue();
      if (image !== null) {
        expect(image.imagePath).assertContain('/images/goods/xiaomi_17t_pro/');
      }
      const missing = await getSpecificationImageAsync(999999, first.specifications);
      expect(missing === null).assertTrue();
    });

    it('登录后可提交订单并按订单号查询', 0, async () => {
      await loginAsync('ZhangSan', '123456');
      const carts = await getCartAsync();
      expect(carts.length > 0).assertTrue();
      const cart = carts[0];
      const unitPrice: number = cart.goods.discountedPrice !== null ? cart.goods.discountedPrice :
        (cart.goods.price !== null ? cart.goods.price : 0);
      const order = await submitOrderAsync(cart, 2);
      expect(order.id > 0).assertTrue();
      expect(order.address).assertEqual('江苏省南京市仙林区测试地址');
      expect(order.phone).assertEqual('13800138000');
      expect(order.state).assertEqual('WAITING_FOR_PAYMENT');
      expect(order.totalPrice).assertEqual(unitPrice * 2);

      const fetched = await getOrderAsync(order.id);
      expect(fetched.id).assertEqual(order.id);
      expect(fetched.address).assertEqual(order.address);
      expect(fetched.state).assertEqual('WAITING_FOR_PAYMENT');
    });

    it('新用户可加购商品并删除购物车项', 0, async () => {
      await loginAsync('ZhangSan', '123456');
      const seededCarts = await getCartAsync();
      expect(seededCarts.length > 0).assertTrue();
      const sample = seededCarts[0];
      const goodsId = sample.goods.id;
      const specifications = sample.specifications;

      logout();
      const username = uniqueUsername('DevCart');
      await registerAsync(username, 'cart123456');
      await loginAsync(username, 'cart123456');
      const emptyCarts = await getCartAsync();
      expect(emptyCarts.length).assertEqual(0);

      addToShoppingCart(goodsId, specifications, 1);
      const cartsAfterAdd = await updateCartUntil(true, 24);
      expect(cartsAfterAdd.length).assertEqual(1);
      expect(cartsAfterAdd[0].goods.id).assertEqual(goodsId);
      expect(cartsAfterAdd[0].quantity).assertEqual(1);
      const cartId = cartsAfterAdd[0].id;

      await deleteCartAsync(cartId);
      const cartsAfterDelete = await updateCartUntil(false, 24);
      expect(cartsAfterDelete.length).assertEqual(0);
    });
  });
}
