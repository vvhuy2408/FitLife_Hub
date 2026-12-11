import { USE_COMMON_AUTH } from '../auth-mode'
import { createApiClient } from '../api-client.mjs'
import { apiRequest } from '../auth-session'

const legacyRequest = createApiClient({ getToken: () => sessionStorage.getItem('fitlife.pt.token') || '' })

export async function requestPt(path, options) {
  try {
    const request = USE_COMMON_AUTH ? apiRequest : legacyRequest
    return await request(`/pt${path}`, options)
  } catch (error) {
    return { success: false, code: error.code, message: error.message }
  }
}
