export class ApiError extends Error {
  constructor(message, status, code) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
  }
}

/** Inject a trusted fetch implementation when embedding in the common web shell. */
export function createPtApi({ baseUrl = '/api/pt', token, fetchImpl = globalThis.fetch } = {}) {
  const base = baseUrl.replace(/\/$/, '');
  async function request(path, { method = 'GET', body, signal } = {}) {
    const headers = { Accept: 'application/json' };
    if (token) headers.Authorization = `Bearer ${token}`;
    if (body !== undefined) headers['Content-Type'] = 'application/json';
    let response;
    try {
      response = await fetchImpl(`${base}${path}`, {
        method, headers, signal,
        ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
      });
    } catch (error) {
      if (error.name === 'AbortError') throw error;
      const message = method === 'GET'
        ? 'Không kết nối được máy chủ. Vui lòng tải lại dữ liệu.'
        : 'Kết nối bị gián đoạn. Hãy tải lại dữ liệu để kiểm tra kết quả trước khi gửi lại.';
      throw new ApiError(message, 0, 'NETWORK');
    }
    let payload;
    try { payload = await response.json(); }
    catch {
      throw new ApiError('Máy chủ chưa trả được dữ liệu. Vui lòng tải lại để kiểm tra.', response.status, 'INVALID_RESPONSE');
    }
    if (!response.ok) {
      throw new ApiError(payload.error?.message || 'Thao tác chưa thực hiện được.', response.status, payload.error?.code);
    }
    return payload.data;
  }
  return {
    get: (path, signal) => request(path, { signal }),
    post: (path, body = {}) => request(path, { method: 'POST', body }),
    put: (path, body) => request(path, { method: 'PUT', body }),
  };
}
