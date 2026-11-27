export function createHuyClient({ baseUrl = '/api', getToken = () => '', fetchImpl = (...args) => fetch(...args), timeoutMs = 15000 } = {}) {
  return async (path, { method = 'GET', body, token = getToken(), signal, raw = false } = {}) => {
    const controller = new AbortController();
    const abort = () => controller.abort();
    signal?.addEventListener('abort', abort, { once: true });
    if (signal?.aborted) controller.abort();
    const timer = setTimeout(abort, timeoutMs);
    try {
      const response = await fetchImpl(baseUrl.replace(/\/$/, '') + path, {
        method, signal: controller.signal, credentials: 'same-origin',
        headers: { ...(token ? { Authorization: `Bearer ${token}` } : {}), ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}) },
        ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
      });
      let result;
      try { result = await response.json(); } catch { throw Object.assign(new Error('API trả dữ liệu không hợp lệ. Hãy kiểm tra lại dữ liệu trước khi gửi lại.'), { code: 'INVALID_RESPONSE', status: response.status }); }
      if (!response.ok) throw Object.assign(new Error(result?.error?.message || 'Không xử lý được yêu cầu.'), { code: result?.error?.code || 'HTTP_ERROR', status: response.status });
      if (!result || typeof result !== 'object' || (raw ? result.success !== true : !Object.hasOwn(result, 'data'))) {
        throw Object.assign(new Error('Kết quả API thiếu dữ liệu.'), { code: 'INVALID_RESPONSE' });
      }
      if (raw) return result;
      return { success: true, data: result.data };
    } catch (error) {
      if (signal?.aborted) throw Object.assign(error, { cancelled: true });
      if (typeof error.code === 'string') throw error;
      throw Object.assign(new Error(method === 'GET' ? 'Không tải được dữ liệu. Kiểm tra kết nối rồi tải lại.'
        : 'Chưa nhận được kết quả thao tác. Hãy tải lại lịch sử hoặc nhật ký trước khi quyết định gửi lại.'), { code: 'NETWORK_ERROR', uncertain: method !== 'GET' });
    } finally { clearTimeout(timer); signal?.removeEventListener('abort', abort); }
  };
}
