# Offline AI exam assistant: how to use it

Everything runs locally on this laptop. No internet is needed or used.

| Part | What it does |
|---|---|
| **Ollama** (tray icon, starts with Windows) | Runs the models on the RTX 3070 Ti |
| `gpt-oss:20b` | Answers questions (default since 2026-12-05; it won a 7-question test on the 2024 exam) |
| `gemma4:26b-a4b-it-qat` | Backup / second opinion (equally accurate, 2× slower, sometimes cuts off long answers) |
| `nomic-embed-text` | Searches your course files |
| **AnythingLLM** (Start menu) | The chat app. Workspace: **Acoustics 34840** |

The workspace holds 54 documents: all 32 course PDFs and slide decks, 5 past-exam solution PDFs, and 17 files from the `AI transcriptions (image content)` folder. Those are text versions of the 175 slides and pages that were only images (equations, plots, scans).

`qwen3-vl:8b-instruct` is also installed. It's the vision model that made the transcriptions, and you don't need it in the exam.

## ⚠️ Don't change the settings
- If AnythingLLM shows a **welcome or setup screen, skip it** and don't pick a provider. Changing the LLM or embedder resets the setup, and **changing the embedder wipes the search index**.
- In the workspace, leave the chat model on the default (**gpt-oss:20b**). Don't pick `qwen3-vl` for chatting.
- Check it's set up correctly: Settings → AI Providers → LLM = **Ollama / gpt-oss:20b**, Embedder = **Ollama / nomic-embed-text**.

## Before the exam (at home, still online)
1. Turn Wi-Fi **off** (Airplane mode) and Bluetooth off.
2. Check that the Ollama llama icon is in the system tray. If it isn't, open **Ollama** from the Start menu.
3. Open **AnythingLLM**, then the **Acoustics 34840** workspace, and ask a test question such as *"What is the mass law for sound insulation?"*. You should get an answer with source documents listed under it.
4. If that works offline at home, it will work in the exam room too.

## In the exam
- Plug into power if you can. The GPU drains the battery in about 1–1.5 hours.
- Expect about **30–70 s** for a multiple-choice or formula question and **2–3 min** for a long calculation. The first question takes about 30–60 s longer while the 14 GB model loads, so ask a warm-up question at the start.
- **Known weak spots from testing:** every model failed the monopole particle-velocity question (it forgot the near-field term (1 + 1/jkr)), and gpt-oss forgot the √2 factor for where vibration isolation starts. It also once wrote the coincidence frequency as f_c·sin²θ when it should be f_c / sin²θ. **Always check the formula it gives against the formula sheet.**
- **Ask for the formula and the source, then do the arithmetic yourself on a calculator.** Small models get logarithms and dB addition wrong.
- Good question patterns:
  - "Which formula from the course gives the transmission loss of a single wall? Define symbols and units."
  - "Find a past exam question about reverberation time and show how it was solved."
  - "Explain the difference between A-weighting and C-weighting according to the course notes."
- If an answer says "Not found in course material", open the files yourself. Every original PDF is still in this folder.
- The `AI transcriptions` files were made by a vision model and may contain errors. Check equations against the original slide.

## One-click setup / repair
Double-click **`SETUP EXAM ASSISTANT.bat`** in this folder (it runs `setup-exam-assistant.ps1`). It:
1. Starts Ollama and downloads `gpt-oss:20b` and `nomic-embed-text` if they're missing.
2. Starts AnythingLLM.
3. Applies all the settings.
4. Creates or updates the **Acoustics 34840** workspace.
5. Uploads any course PDFs, slide decks and transcription files that aren't in it yet.

You can run it as often as you like; it only adds what's missing. Use it after a reinstall, a settings reset, or when you've added new PDFs to this folder.
- Check without changing anything: run `SETUP EXAM ASSISTANT.bat -DryRun` from a terminal in this folder.
- Also ask one test question at the end: `SETUP EXAM ASSISTANT.bat -Test`.
- New slides that are only images (scans, pictures of equations) still need transcribing first. Ask Claude to do it, because the script uploads them as they are.
- Always run it by double-clicking, **not from inside the Claude app**. If the script detects it's running inside a packaged app, it refuses to launch AnythingLLM, because AnythingLLM's data would then be hidden in that app's private folder.

## If something breaks
- AnythingLLM says it can't reach the model: open **Ollama** from the Start menu and wait 5 s.
- Very slow answers: close Chrome, games and other GPU-heavy apps.
