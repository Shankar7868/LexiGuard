<div align="center">
  <img src="https://raw.githubusercontent.com/lucide-icons/lucide/main/icons/shield-check.svg" width="100" height="100" alt="LexiGuard Logo">
  <h1>🛡️ LexiGuard</h1>
  <p><strong>AI-Powered Terms & Conditions Analysis Platform</strong></p>
  
  [![Vercel Deployment](https://img.shields.io/badge/Deployed_on-Vercel-black?logo=vercel)](#)
  [![React](https://img.shields.io/badge/Frontend-React_18-blue?logo=react)](#)
  [![n8n](https://img.shields.io/badge/Backend-n8n_Workflow-ff6600?logo=n8n)](#)
  [![AI](https://img.shields.io/badge/AI_Engine-Google_Gemini-4285F4?logo=google)](#)
</div>

---

## 📖 Overview

**LexiGuard** is an intelligent assistant designed to protect consumers by instantly analyzing long, complex Terms & Conditions (T&C) documents. Simply upload a PDF of the agreement, ask a question (e.g., *"Can they sell my data?"* or *"Is this fair?"*), and LexiGuard will extract the exact clauses and explain them in simple, everyday language.

## ✨ Features

- 📄 **Client-Side PDF Parsing:** Securely extracts text from PDFs directly in the browser using Mozilla's `pdfjs-dist`, preventing server memory crashes.
- 🧠 **Multi-Agent AI Routing:** Uses a specialized Intent Classifier Agent to route your request to the best AI model (Summary, Fairness Audit, or Specific Concern).
- ⚡ **Resilient Architecture:** Features an automated 20-attempt retry mechanism to ensure you always get an answer, even if the backend is under heavy load.
- 🎨 **Beautiful UI:** A clean, glassmorphism-inspired interface with seamless markdown rendering for AI responses.

## 🏗️ Architecture

LexiGuard is built with a highly decoupled modern stack:

1. **Frontend (Vercel):** React + Vite application that handles UI, client-side PDF text extraction, and resilient backend polling.
2. **API Gateway (Vercel Serverless):** A lightweight proxy (`api/analyze.js`) that forwards requests over HTTPS to the ngrok static tunnel (`https://haste-had-crock.ngrok-free.dev/webhook/LexiGuard` by default, or `N8N_WEBHOOK_URL` env var).
3. **Backend Engine (Local Docker Desktop + n8n + ngrok):** An automated workflow orchestrator running locally in Docker Desktop, exposed publicly via an ngrok static domain (`haste-had-crock.ngrok-free.dev`).
4. **AI Models (Google Gemini 2.5 Flash):** Performs the heavy lifting of semantic understanding and intent classification.

---

## 🚀 Getting Started

### 1. Frontend Setup
The frontend is built with React and Vite.

```bash
# Navigate to the app directory
cd lexiguard-app

# Install dependencies
npm install

# Run the local development server
npm run dev
```

### 2. Backend Setup (Local n8n in Docker Desktop + ngrok)
LexiGuard's backend runs locally in **Docker Desktop** with **n8n** and an **ngrok** static tunnel (`https://haste-had-crock.ngrok-free.dev`).

#### Option A: Share the already-running EduGenie n8n + ngrok stack
If `edugenie-n8n` (port `5678`) and `edugenie-ngrok` (`https://haste-had-crock.ngrok-free.dev`) are already running in Docker Desktop:
1. Open `http://localhost:5678`.
2. Import [`n8n/workflow_details.json`](n8n/workflow_details.json) into n8n.
3. Configure your **Google Gemini (PaLM) API** credentials on the Gemini nodes and **Activate** the workflow.
4. Your webhook is immediately reachable locally at `http://localhost:5678/webhook/LexiGuard` and publicly at `https://haste-had-crock.ngrok-free.dev/webhook/LexiGuard`.

#### Option B: Run LexiGuard's standalone Docker Compose stack
(Stop `edugenie-n8n` / `edugenie-ngrok` first if they share port `5678` and the static ngrok domain.)
1. Copy `.env.docker.example` to `.env.docker` and set your `NGROK_AUTHTOKEN`:
   ```bash
   cp .env.docker.example .env.docker
   ```
2. Start n8n and ngrok in Docker Desktop:
   ```bash
   docker compose --env-file .env.docker up -d
   ```
3. Open `http://localhost:5678`, import [`n8n/workflow_details.json`](n8n/workflow_details.json), attach your Google Gemini credentials, and **Activate** the workflow.

### 3. Vercel Deployment
To deploy this project to Vercel:
1. Push this repository to GitHub.
2. Import the repository into your Vercel Dashboard.
3. Set the **Root Directory** in Vercel to `lexiguard-app`.
4. (Optional) Set `N8N_WEBHOOK_URL` in Vercel Environment Variables if you change your ngrok domain (defaults to `https://haste-had-crock.ngrok-free.dev/webhook/LexiGuard`).
5. Deploy! Keep Docker Desktop (`n8n` + `ngrok`) running whenever the live Vercel app handles requests.

## 🛠️ Built With
- **React.js** - Frontend UI library
- **Vite** - Build tool
- **pdfjs-dist** - Client-side PDF text extraction
- **React Markdown** - Beautiful LLM response formatting
- **n8n** - Backend workflow automation
- **Google Gemini** - Generative AI Models

## 🛡️ License
This project is open-source and available under the MIT License.
