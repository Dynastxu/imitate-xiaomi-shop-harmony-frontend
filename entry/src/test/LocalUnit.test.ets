import { describe, it, expect } from '@ohos/hypium';
import { isBlank, minPrice } from '../main/ets/utils/function';
import { logout } from '../main/ets/network/logout';
import { OrderState, PaymentMethod } from '../main/ets/data/entity';

export default function localUnitTest() {
  describe('工具函数 isBlank', () => {
    it('空字符串返回 true', 0, () => {
      expect(isBlank('')).assertTrue();
    });
    it('仅含空格的字符串返回 true', 0, () => {
      expect(isBlank('   \t\n')).assertTrue();
    });
    it('普通文本返回 false', 0, () => {
      expect(isBlank('Xiaomi')).assertFalse();
      expect(isBlank('  x  ')).assertFalse();
    });
  });

  describe('工具函数 minPrice', () => {
    it('返回多个价格中的最小值', 0, () => {
      expect(minPrice(4299, 3999, 4799)).assertEqual(3999);
    });
    it('忽略 null 值', 0, () => {
      expect(minPrice(null, 99, 12.5, null)).assertEqual(12.5);
    });
    it('支持负数和小数', 0, () => {
      expect(minPrice(-10.5, 0.5, 3)).assertEqual(-10.5);
    });
    it('保留零值作为有效价格', 0, () => {
      expect(minPrice(0, 5)).assertEqual(0);
    });
    it('只有一个有效价格时返回该价格', 0, () => {
      expect(minPrice(null, 2499)).assertEqual(2499);
    });
    it('全部为 null 时返回 Infinity', 0, () => {
      expect(minPrice(null, null) === Infinity).assertTrue();
    });
  });

  describe('订单与支付枚举', () => {
    it('支付方式枚举值与后端一致', 0, () => {
      expect(PaymentMethod.Alipay).assertEqual('ALIPAY');
      expect(PaymentMethod.WechatPay).assertEqual('WECHAT_PAY');
      expect(PaymentMethod.DebitCard).assertEqual('DEBIT_CARD');
      expect(PaymentMethod.CreditCard).assertEqual('CREDIT_CARD');
    });
    it('订单状态枚举值与后端一致', 0, () => {
      expect(OrderState.NotYetShipped).assertEqual('NOT_YET_SHIPPED');
      expect(OrderState.InTransit).assertEqual('IN_TRANSIT');
      expect(OrderState.Canceled).assertEqual('CANCELED');
      expect(OrderState.Delivered).assertEqual('DELIVERED');
      expect(OrderState.Received).assertEqual('RECEIVED');
      expect(OrderState.WaitingForPayment).assertEqual('WAITING_FOR_PAYMENT');
    });
  });

}