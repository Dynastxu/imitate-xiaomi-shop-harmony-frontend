import { setWindowSystemBarColor } from '../utils/ui';
import { CategoryContent } from './CategoryContent';
import { HomeContent } from './HomeContent';
import { ProfileContent } from './ProfileContent';
import { ShoppingCartContent } from './ShoppingCartContent';

@Entry
@Component
struct Index {
  @StorageLink('currentTabIndex') currentTabIndex: number = 0

  @Provide navPathStack: NavPathStack = new NavPathStack()
  @Provide shoppingCartRefreshTrigger: number = 0

  aboutToAppear() {
    AppStorage.setOrCreate('currentTabIndex', 0)
    AppStorage.setOrCreate('shoppingCartRefreshTrigger', 0)
  }

  @Builder
  buildTabBar(
    icon: string | Resource,
    selectedIcon: string | Resource,
    text: string | Resource,
    index: number
  ) {
    Column() {
      Image(this.currentTabIndex == index ? selectedIcon : icon).width(19)
      Text(text).fontSize(11)
        .fontColor(this.currentTabIndex == index ? '#FF6B6B' : '#999999')//选中时字体颜色
    }
  }

    build() {
    Navigation(this.navPathStack) {
      Tabs({ index: this.currentTabIndex }) {
        TabContent() {
          HomeContent()
        }
        .tabBar(this.buildTabBar(
          $r("app.media.house"),
          $r("app.media.house_highlight"),
          "首页",
          0
        ))

        TabContent() {
          CategoryContent()
        }
        .tabBar(this.buildTabBar(
          $r("app.media.layout_list"),
          $r("app.media.layout_list_highlight"),
          "分类",
          1
        ))

        TabContent() {
          Text("服务内容")
        }
        .tabBar(this.buildTabBar(
          $r("app.media.heart"),
          $r("app.media.heart_highlight"),
          "服务",
          2
        ))

        TabContent() {
          ShoppingCartContent()
        }
        .tabBar(this.buildTabBar(
          $r("app.media.shopping_cart"),
          $r("app.media.shopping_cart_highlight"),
          "购物车",
          3
        ))

        TabContent() {
          ProfileContent()
        }
        .tabBar(this.buildTabBar(
          $r("app.media.user_round"),
          $r("app.media.user_round_highlight"),
          "我的",
          4
        ))
        .onWillShow(() => {
          setWindowSystemBarColor('#000000')
        })
      }
      .barPosition(BarPosition.End)
      .barBackgroundColor($r("app.color.background"))
      .animationDuration(0)
      .onChange((index: number) => {
        this.currentTabIndex = index;
        AppStorage.set('currentTabIndex', index);
        if (index === 3) {
          this.shoppingCartRefreshTrigger++;
        }
      })
    }
    .hideToolBar(true)
    .mode(NavigationMode.Stack)
  }
}