@Entry
@Component
struct  Start {
private timer: number |undefined=undefined;

onPageShow(): void {
  this.timer=setTimeout(()=>{
    const router=this.getUIContext().getRouter();
    router.pushUrl({url:"pages/Index"});

  },3000);
}


  build() {
    Stack({alignContent:Alignment.TopEnd}) {

      Image($r('app.media.first'))
        .width("100%")
        .height("100%")

      Button("跳过")
        .width(60)
        .fontColor(0X333)
        .backgroundColor(0xffffff)
        .borderRadius(14)
        .margin({right: 10 ,top: 40})

        .onClick(()=>{
          clearTimeout(this.timer);
          const router=this.getUIContext().getRouter();
          router.pushUrl({url:"pages/Index"});
        })

    }
    .width("100%")
    .height("100%")

  }
}
