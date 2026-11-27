export const USE_COMMON_AUTH = import.meta.env.VITE_AUTH_MODE !== 'token'
export const USE_PT_MOCK = !USE_COMMON_AUTH && import.meta.env.VITE_PT_USE_MOCK !== 'false'
