import { describe, it, expect, beforeAll } from '@ohos/hypium';
import { abilityDelegatorRegistry, Driver, ON } from '@kit.TestKit';

const BUNDLE = 'com.dynastxu.cdg3s_harmony';

export default function abilityTest() {
  describe('设备端应用启动与页面冒烟测试', () => {
    beforeAll(async () => {
      const delegator = abilityDelegatorRegistry.getAbilityDelegator();
      await delegator.executeShellCommand('aa start -b ' + BUNDLE + ' -a EntryAbility -m entry');
      await new Promise<void>((resolve: () => void) => {
        setTimeout(() => resolve(), 1500);
      });
    });

    it('首页能够启动并展示底部导航', 0, async () => {
      const driver = Driver.create();
      await driver.delayMs(2500);
      await driver.assertComponentExist(ON.text('首页'));
      await driver.assertComponentExist(ON.text('分类'));
      await driver.assertComponentExist(ON.text('服务'));
      await driver.assertComponentExist(ON.text('购物车'));
      await driver.assertComponentExist(ON.text('我的'));
    });

    it('点击底部导航可进入我的页面', 0, async () => {
      const driver = Driver.create();
      const mine = await driver.findComponent(ON.text('我的'));
      await mine.click();
      await driver.delayMs(1200);
      await driver.assertComponentExist(ON.text('登录/注册 >'));
      await driver.assertComponentExist(ON.text('精选好物'));
    });
  });
}
