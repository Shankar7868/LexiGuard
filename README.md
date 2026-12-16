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
2. **API Gateway (Vercel Serverless):** A lightweight proxy (`api/analyze.js`) that forwards requests over HTTPS to your LexiGuard ngrok static tunnel (`N8N_WEBHOOK_URL` env var or configured fallback).
3. **Backend Engine (Local Docker Desktop + n8n + ngrok):** Dedicated, independent containers (`lexiguard-n8n` on host port `5679` and `lexiguard-ngrok` on `4041`) running locally in Docker Desktop, exposed publicly via LexiGuard's own ngrok static domain.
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

### 2. Backend Setup (Dedicated Local n8n in Docker Desktop + ngrok)
LexiGuard runs its own independent Docker Compose stack (`lexiguard-n8n` on host port `5679`, `lexiguard-ngrok` inspector on `4041`, and its own `lexiguard_n8n_data` volume), so it never conflicts with other local n8n stacks.

1. Copy `.env.docker.example` to `.env.docker` and set your LexiGuard `NGROK_AUTHTOKEN` and `NGROK_DOMAIN`:
   ```bash
   cp .env.docker.example .env.docker
   ```
2. Start LexiGuard's n8n and ngrok containers in Docker Desktop:
   ```bash
   docker compose --env-file .env.docker up -d
   ```
3. Open `http://localhost:5679`, import [`n8n/workflow_details.json`](n8n/workflow_details.json), attach your Google Gemini credentials, and **Activate** the workflow.
4. Your webhook is reachable locally at `http://localhost:5679/webhook/LexiGuard` and publicly at `https://<NGROK_DOMAIN>/webhook/LexiGuard`.

### 3. Vercel Deployment
To deploy this project to Vercel:
1. Push this repository to GitHub.
2. Import the repository into your Vercel Dashboard.
3. Set the **Root Directory** in Vercel to `lexiguard-app`.
4. Set `N8N_WEBHOOK_URL` in Vercel Environment Variables to `https://<NGROK_DOMAIN>/webhook/LexiGuard` (or update the fallback in `api/analyze.js`).
5. Deploy! Keep Docker Desktop (`lexiguard-n8n` + `lexiguard-ngrok`) running whenever the live Vercel app handles requests.

## 🛠️ Built With
- **React.js** - Frontend UI library
- **Vite** - Build tool
- **pdfjs-dist** - Client-side PDF text extraction
- **React Markdown** - Beautiful LLM response formatting
- **n8n** - Backend workflow automation
- **Google Gemini** - Generative AI Models

## 🛡️ License
This project is open-source and available under the MIT License.
