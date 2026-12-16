# LexiGuard React Application (Vite)

This is the production-ready Vite frontend designed specifically for the **LexiGuard** n8n AI workflow.

## Features
- **Premium UI:** Glassmorphism design with a dark mode gradient theme.
- **Responsive:** Fully responsive across all devices.
- **Secure Architecture:** Built with Vite for the frontend, and uses **Vercel Serverless Functions** (`api/analyze.js`) to proxy requests in production to your ngrok static URL (`https://haste-had-crock.ngrok-free.dev/webhook/LexiGuard`), while Vite's dev proxy forwards `/api/analyze` directly to `http://localhost:5678/webhook/LexiGuard` during local development.

## 1. Local Development (Testing it out)

To run the application locally on your machine and test it:

1. Open your terminal in this directory (`C:\Users\karur\LexiGuard\lexiguard-app`).
2. Run the development server:
   ```bash
   npm run dev
   ```
3. Open `http://localhost:5173` in your browser.

## 2. Production Deployment (Vercel)

1. Go to [Vercel.com](https://vercel.com/) and log in with your GitHub account.
2. Click **Add New... -> Project**.
3. Import your `LexiGuard` repository from GitHub.
4. Set the **Root Directory** to `lexiguard-app`.
5. Vercel will automatically detect the **Vite** framework.
6. Click **Deploy**.

Within 60 seconds, Vercel will provide you with a live, production-ready HTTPS URL for your application!

## How it Connects to Local n8n + ngrok
- **Local Development (`npm run dev`):** Requests to `/api/analyze` proxy to `http://localhost:5678/webhook/LexiGuard` (override via `VITE_N8N_WEBHOOK_URL` in `.env.local`).
- **Production (Vercel):** `api/analyze.js` forwards requests to `process.env.N8N_WEBHOOK_URL` or defaults to `https://haste-had-crock.ngrok-free.dev/webhook/LexiGuard`.

If your ngrok static domain ever changes, update `N8N_WEBHOOK_URL` in Vercel Environment Variables (or the fallback in `api/analyze.js`) and `NGROK_DOMAIN` in `.env.docker`.
