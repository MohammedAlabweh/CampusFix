import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// In development, calls to /api go to the .NET API, so the browser
// never has to deal with cross-origin requests.
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: { '/api': 'http://localhost:5080' },
  },
})
