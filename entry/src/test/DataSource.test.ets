import { describe, it, expect } from '@ohos/hypium';
import { BaseDataSource } from '../main/ets/data/BaseDataSource';
import { CategoryDataSource, CategoryGoodsDataSource } from '../main/ets/data/CategoryDataSource';

class TestDataSource extends BaseDataSource<string> {
  protected readonly logTag: string = 'TestDataSource';

  constructor() {
    super(null, false);
  }

  public addLocalItem(item: string): void {
    this.data.push(item);
  }

  public triggerNotify(): void {
    this.notifyDataRefresh();
  }

  public triggerLoadOver(onLoadOver?: () => void): void {
    this.onLoadOver(onLoadOver);
  }

  public markLoading(): void {
    this.isLoadingData = true;
  }
}

class RecordingListener implements DataChangeListener {
  public reloadCount: number = 0;

  onDataReloaded(): void {
    this.reloadCount++;
  }

  onDataAdded(index: number): void {
  }

  onDataAdd(index: number): void {
  }

  onDataMoved(from: number, to: number): void {
  }

  onDataMove(from: number, to: number): void {
  }

  onDataDeleted(index: number): void {
  }

  onDataDelete(index: number): void {
  }

  onDataChanged(index: number): void {
  }

  onDataChange(index: number): void {
  }

  onDatasetChange(dataOperations: DataOperation[]): void {
  }

  totalCount(): number {
    return this.reloadCount;
  }
}

export default function dataSourceTest() {
  describe('BaseDataSource 数据访问', () => {
    it('初始为空且未处于加载状态', 0, () => {
      const source = new TestDataSource();
      expect(source.totalCount()).assertEqual(0);
      expect(source.getFullData().length).assertEqual(0);
      expect(source.getIsLoadingData()).assertFalse();
    });

    it('getData 按索引返回数据', 0, () => {
      const source = new TestDataSource();
      source.addLocalItem('Xiaomi 17T Pro');
      source.addLocalItem('Xiaomi 17T');
      expect(source.totalCount()).assertEqual(2);
      expect(source.getData(0)).assertEqual('Xiaomi 17T Pro');
      expect(source.getData(1)).assertEqual('Xiaomi 17T');
      expect(source.getFullData().length).assertEqual(2);
    });

    it('注册监听器后数据刷新会收到一次通知', 0, () => {
      const source = new TestDataSource();
      const listener = new RecordingListener();
      source.registerDataChangeListener(listener);
      source.registerDataChangeListener(listener);
      source.triggerNotify();
      expect(listener.reloadCount).assertEqual(1);
    });

    it('支持多个监听器并分别通知', 0, () => {
      const source = new TestDataSource();
      const first = new RecordingListener();
      const second = new RecordingListener();
      source.registerDataChangeListener(first);
      source.registerDataChangeListener(second);
      source.triggerNotify();
      expect(first.reloadCount).assertEqual(1);
      expect(second.reloadCount).assertEqual(1);
    });

    it('注销后不再接收通知', 0, () => {
      const source = new TestDataSource();
      const first = new RecordingListener();
      const second = new RecordingListener();
      source.registerDataChangeListener(first);
      source.registerDataChangeListener(second);
      source.unregisterDataChangeListener(first);
      source.unregisterDataChangeListener(new RecordingListener());
      source.triggerNotify();
      expect(first.reloadCount).assertEqual(0);
      expect(second.reloadCount).assertEqual(1);
    });

    it('加载结束会重置加载状态并执行回调', 0, () => {
      const source = new TestDataSource();
      const listener = new RecordingListener();
      let callbackCount = 0;
      source.registerDataChangeListener(listener);
      source.markLoading();
      expect(source.getIsLoadingData()).assertTrue();
      source.triggerLoadOver(() => {
        callbackCount++;
      });
      expect(source.getIsLoadingData()).assertFalse();
      expect(callbackCount).assertEqual(1);
      expect(listener.reloadCount).assertEqual(1);
    });

    it('未提供加载结束回调时也能正常通知', 0, () => {
      const source = new TestDataSource();
      const listener = new RecordingListener();
      source.registerDataChangeListener(listener);
      source.markLoading();
      source.triggerLoadOver();
      expect(source.getIsLoadingData()).assertFalse();
      expect(listener.reloadCount).assertEqual(1);
    });
  });

  describe('分类数据源初始化', () => {
    it('无效分类 id 不发起请求且数据为空', 0, () => {
      const source = new CategoryDataSource(-1);
      expect(source.totalCount()).assertEqual(0);
      expect(source.getFullData().length).assertEqual(0);
      expect(source.getIsLoadingData()).assertFalse();
    });

    it('无效分类 id 的商品数据源不加载数据', 0, () => {
      const goodsSource = new CategoryGoodsDataSource(-1);
      expect(goodsSource.totalCount()).assertEqual(0);
      expect(goodsSource.getFullData().length).assertEqual(0);
      expect(goodsSource.getIsLoadingData()).assertFalse();
    });
  });
}
