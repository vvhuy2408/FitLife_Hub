import { huyRequest } from '../huy-session'

// CN03 luôn dùng API thật, cùng phiên và transaction thanh toán của module bán gói.
export const getRenewalData = async (maHV, options) => {
  const [packages, registrations, vouchers, invoices] = await Promise.all([
    huyRequest('/ban-goi/goi', options),
    huyRequest(`/ban-goi/hoi-vien/${maHV}/gia-han`, options),
    huyRequest(`/ban-goi/hoi-vien/${maHV}/voucher`, options),
    huyRequest(`/ban-goi/hoi-vien/${maHV}/hoa-don?soDong=50`, options),
  ])
  return { packages: packages.data, registrations: registrations.data, vouchers: vouchers.data, invoices: invoices.data }
}
export const renewPackage = body => huyRequest('/ban-goi/hoa-don', { method: 'POST', body })
export const getRenewalInvoice = (maHD, options) => huyRequest(`/ban-goi/hoa-don/${maHD}`, options)
