import React from 'react'
import { AppProvider } from './context/AppContext'
import Layout from './components/Layout'
import ToastContainer from './components/ToastContainer'

export default function App() {
  return (
    <AppProvider>
      <Layout />
      <ToastContainer />
    </AppProvider>
  )
}
