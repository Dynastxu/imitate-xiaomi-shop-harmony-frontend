import { OrderItem } from "../data/entity"

export interface RegisterRequest {
  username: string
  password: string
}

export interface RegisterResponse {
  success: boolean
  message: string
}

export interface LoginRequest {
  username: string
  password: string
}

export interface LoginResponse {
  success: boolean
  message: string
  token: string
}

export interface GetNicknameResponse{
  nickname: string
}

export interface AddOrderRequest {
  username: string
  address: string
  recipient: string
  phone: string
  remark: string
  orderItems: OrderItem[]
}