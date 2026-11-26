// Token local chỉ giữ trong phiên trình duyệt, không đưa lên URL hoặc log.
// Máy chủ vẫn xác thực token và kiểm tra chủ thể trong từng thủ tục SQL.
export async function requestPt(path, { method = 'GET', body } = {}) {
  try {
    const token = sessionStorage.getItem('fitlife.pt.token') || ''
    const response = await fetch(`/api/pt${path}`, {
      method,
      headers: {
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
      },
      ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
      cache: 'no-store',
    })
    let result
    try {
      result = await response.json()
    } catch {
      return { success: false, code: 'INVALID_RESPONSE', message: 'API PT trả dữ liệu không hợp lệ. Kiểm tra kết nối API.' }
    }
    if (!response.ok || result?.error) {
      return {
        success: false,
        code: String(result?.error?.code || response.status),
        message: result?.error?.message || 'Không xử lý được yêu cầu. Vui lòng kiểm tra lại.',
      }
    }
    if (!result || !Object.hasOwn(result, 'data')) {
      return { success: false, code: 'INVALID_RESPONSE', message: 'API PT chưa trả dữ liệu theo hợp đồng.' }
    }
    return { success: true, data: result.data }
  } catch {
    // Lệnh ghi có thể đã tới máy chủ: đọc lại dữ liệu trước khi thao tác tiếp.
    return {
      success: false,
      code: 'NETWORK_ERROR',
      message: 'Mất kết nối API PT. Tải lại dữ liệu để kiểm tra kết quả trước khi gửi lại thao tác.',
    }
  }
}
