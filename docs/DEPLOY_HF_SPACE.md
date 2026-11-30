# Deploying HealthMate AI API to Hugging Face Spaces (Free, No Credit Card)

Hugging Face Spaces provides **free CPU hosting (16 GB RAM, 2 vCPU)** with a public `HTTPS` URL and **never requires a credit card**.

---

## 1. Create the Space (Browser, 1 minute)
1. Go to https://huggingface.co/new-space (sign in / create a free account).
2. **Space name**: `healthmate-ai-api`
3. **License**: `mit`
4. **Select the Space SDK**: choose **Docker** → **Blank**
5. **Space hardware**: **CPU basic · 2 vCPU · 16 GB · FREE**
6. **Visibility**: **Public**
7. Click **Create Space**.

---

## 2. Push the Repo to Your Space (Terminal, 30 seconds)
In your Space page, copy your Space Git URL (`https://huggingface.co/spaces/<YOUR_HF_USERNAME>/healthmate-ai-api`), or run:

```bash
# From the healthmate-ai repo root:
git checkout -b hf-space
# Add the required HF Space header to README.md on this branch only:
python -c "p='README.md'; t=open(p,encoding='utf-8').read(); open(p,'w',encoding='utf-8').write('---\ntitle: HealthMate AI API\nsdk: docker\napp_port: 7860\n---\n\n'+t)"
git add README.md && git commit -m "chore: add HF Space Docker header"
git remote add hf https://huggingface.co/spaces/<YOUR_HF_USERNAME>/healthmate-ai-api
git push hf hf-space:main
git checkout main
```

*(Hugging Face will prompt for your HF username and a **Write Access Token** from https://huggingface.co/settings/tokens.)*

---

## 3. Get Your Public API URL
Once the Space status turns **Running** (2–3 minutes):
- Your public HTTPS API URL is:
  `https://<YOUR_HF_USERNAME>-healthmate-ai-api.hf.space`
- Verify in browser:
  `https://<YOUR_HF_USERNAME>-healthmate-ai-api.hf.space/health`
- Run smoke test from PC:
  `python scripts/smoke_test_remote.py https://<YOUR_HF_USERNAME>-healthmate-ai-api.hf.space`
