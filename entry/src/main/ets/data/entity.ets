// GoodsInfo 暂时仅用于假数据
export interface GoodsInfo {
  id: number
  uid?: string
  name: string | Resource
  price: number
  originalPrice?: number
  isStartingPrice: boolean
  image: string | Resource
  desc: string | Resource
}

export interface FeaturedRecommendations {
  id: number
  goods: Goods
  introduction: string
}

export interface Category {
  id: number
  name: string
}

export interface GoodsTag {
  id: number
  name: string
  color: string | null
  description: string | null
}

export interface GoodsImage {
  id: number
  imagePath: string
}

export interface Goods {
  id: number
  name: string
  price: number | null
  category: string | null
  discountedPrice: number | null
  startingPrice: number | null
  goodsTag: GoodsTag[]
  images: GoodsImage[]
  mainImage: GoodsImage | null
  specifications: GoodsSpecification[] | null
}

export interface GoodsSpecification {
  name: string
  value: string
}

export interface GoodsSpecificationImage {
  specifications: GoodsSpecification[]
  image: GoodsImage
}

export interface ShoppingCart {
  id: number
  goods: Goods
  specifications: GoodsSpecification[]
  quantity: number
}

export interface OrderItem {
  goods: Goods
  specifications: GoodsSpecification[]
  quantity: number
}

export enum PaymentMethod {
  Alipay = 'ALIPAY',
  WechatPay = 'WECHAT_PAY',
  DebitCard = 'DEBIT_CARD',
  CreditCard = 'CREDIT_CARD',
}

export enum OrderState {
  NotYetShipped = 'NOT_YET_SHIPPED',
  InTransit = 'IN_TRANSIT',
  Canceled = 'CANCELED',
  Delivered = 'DELIVERED',
  Received = 'RECEIVED',
  WaitingForPayment = 'WAITING_FOR_PAYMENT',
}

export interface Order {
  id: number
  goods: OrderItem[]
  createdAt: string
  isPaid: boolean
  paymentMethod: string | null
  paidAt: string | null
  totalPrice: number | null
  actualPayment: number | null
  address: string
  phone: string
  state: string
  finishedAt: string | null
  customerRemark: string | null
  merchantRemark: string | null
}