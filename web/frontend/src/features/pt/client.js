import { USE_COMMON_AUTH } from '../auth-mode'
import { createHuyClient } from '../huy-client.mjs'
import { huyRequest } from '../huy-session'

const legacyRequest = createHuyClient({ getToken: () => sessionStorage.getItem('fitlife.pt.token') || '' })

export async function requestPt(path, options) {
  try {
    const request = USE_COMMON_AUTH ? huyRequest : legacyRequest
    return await request(`/pt${path}`, options)
  } catch (error) {
    return { success: false, code: error.code, message: error.message }
  }
}
