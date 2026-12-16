import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const webhookTarget =
    env.VITE_N8N_WEBHOOK_URL || 'http://localhost:5678/webhook/LexiGuard'

  return {
    plugins: [react()],
    server: {
      proxy: {
        '/api/analyze': {
          target: webhookTarget,
          changeOrigin: true,
          headers: {
            'ngrok-skip-browser-warning': 'true',
          },
          rewrite: () => '', // Removes the /api/analyze path since n8n handles the root target
        },
      },
    },
  }
})
