/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,jsx,ts,tsx}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter', 'sans-serif'],
      },
      colors: {
        sidebar: '#0F172A',
        accent: '#10B981',
        'accent-light': '#D1FAE5',
        'bg-main': '#F8FAFC',
      }
    }
  },
  plugins: []
}
