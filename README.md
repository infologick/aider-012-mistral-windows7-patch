# Aider 0.12.0 + Mistral on Windows 7 (64-bit)

A tested patch to run [Aider](https://aider.chat) v0.12.0 with the **Mistral API** on **Windows 7 64-bit**, for users stuck on **Python 3.8** (the last Python that installs on Win7) and **openai 0.27.6**.

Modern Aider versions require Python 3.9+ and already support Mistral via LiteLLM. This repo is for the "Windows 7 orphans": if you cannot leave Win7, this is the last working combination, patched to talk to Mistral.

---

## Illustration

![Aider 0.12 chatting with Mistral on Windows 7](poc-mistral-crud.png)

*Proof of concept: live chat with Mistral performing local CRUD on files (Aider 0.12, Windows 7 64-bit, Python 3.8).*

---

## What this patch fixes

Aider 0.12.0 speaks the OpenAI API; with `openai` 0.27.6 pointed at `https://api.mistral.ai/v1`:

1. **`models.py`** — declares the Mistral model (name, context window, prices as comments), so Aider stops falling back to GPT-3.5.
2. **`commands.py`** — fixes an incompatibility with the old tokenizer handling.
3. **`coders/base_coder.py`** — fixes the streaming crash:
   `TypeError: sequence item 0: expected str instance, OpenAIObject found`
   (Mistral streams `delta.content` as a **list of objects**; Aider 0.12 expects a string. The patch flattens lists of str / dict / OpenAIObject into text.)

## Requirements (pinned, tested combination)

| Component | Version | Why |
| --- | --- | --- |
| Windows | 7 64-bit | EOL but still in use |
| Python | **3.8.10** (x64) | last installable on Win7 |
| aider-chat | **0.12.0** | last running on Python 3.8 |
| openai | **0.27.6** | pulled automatically by aider 0.12 |
| Mistral API key | — | console.mistral.ai |

## Installation

### 1. Install Python 3.8.10

Download [`python-3.8.10-amd64.exe`](https://www.python.org/ftp/python/3.8.10/python-3.8.10-amd64.exe) (official page: [python.org/downloads/release/python-3810](https://www.python.org/downloads/release/python-3810/)), install, e.g. to `E:\Program Files\Python38`. Python 3.8 is the last version that installs on Windows 7.

### 2. Install Aider 0.12.0 (pinned)

```bat
"E:\Program Files\Python38\python.exe" -m pip install aider-chat==0.12.0
```

Do **not** upgrade: newer versions need Python 3.9+.

### 3. Set your Mistral API key and endpoint

In a command prompt (or permanently via `setx`):

```bat
setx MISTRAL_API_KEY "your-key-here"
setx OPENAI_API_KEY "your-key-here"
setx OPENAI_API_BASE "https://api.mistral.ai/v1"
```

(Open a **new** prompt afterwards so the variables are loaded.)

### 4. Apply this patch

Download/clone this repo, then double-click **`install-aider-mistral.bat`**, or from a prompt:

```bat
install-aider-mistral.bat
```

The script:
- locates your `site-packages\aider` folder automatically,
- **backs up your original files** to `backup-original-aider\`,
- copies the 3 patched files in place.

### 5. Test

```bat
mkdir C:\Users\you\test-aider && cd /d C:\Users\you\test-aider
aider --model mistral-large-latest --no-git
```

Then type at the `>` prompt:

```
Create a file bonjour.php that displays Bonjour in PHP
```

You should see the answer stream live, then:

```
Allow creation of new file bonjour.php? (Y)es/(N)o [Yes]:
```

Answer `y`. Done.

## Usage

Optional per-project config — create `.aider.conf.yml` in your working folder:

```yaml
model: mistral-large-latest
no-git: true
```

Then just run `aider` there. **Aider 0.12 rewrites whole files** (no search/replace diff): commit to your version control (SVN/Git) **before** every session, and review diffs before committing.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `TypeError: sequence item 0: expected str instance, OpenAIObject found` | patch not applied — rerun step 4 |
| `API key does not support mistral-large-latest, falling back...` | `OPENAI_API_BASE` not set, or `models.py` patch missing |
| `No files matched ... Do you want to create the file?` | your `/add` path is wrong — answer `n` and fix the relative path (a file that exists is never "created") |
| accents garbled in the DOS console | run `chcp 65001` before `aider` |
| stream stops/hangs | `--no-stream` works too (non-stream path is patched as well) |

## Files

```
install-aider-mistral.bat    one-click installer (backup + copy)
aider/models.py              patched (Mistral model declared)
aider/commands.py            patched
aider/coders/base_coder.py   patched (streaming fix)
```

## Credits / License

Aider is (c) Paul Gauthier, Apache 2.0. These patch files follow the same license. Patch built and tested on Windows 7 SP1 64-bit with Python 3.8.10 and a Mistral API account (Dec 2026).

---
---

# Version française

## Illustration

![Dialogue Aider 0.12 / Mistral sur Windows 7](poc-mistral-crud2.png)

*Preuve du concept: dialogue en direct avec Mistral réalisant du CRUD sur des fichiers locaux (Aider 0.12, Windows 7 64 bits, Python 3.8).*



Patch testé pour faire tourner **Aider v0.12.0** avec l'**API Mistral** sur **Windows 7 64 bits**, pour les utilisateurs bloqués sur **Python 3.8** (le dernier installable sur Win7) et **openai 0.27.6**.

Les versions modernes d'Aider exigent Python 3.9+ et supportent déjà Mistral via LiteLLM. Ce dépôt s'adresse aux «orphelins de Windows 7»: si vous ne pouvez pas quitter Win7, c'est la dernière combinaison fonctionnelle, patchée pour parler à Mistral.ai.

**Ce que le patch corrige**: (1) `models.py` déclare le modèle Mistral (Aider ne retombe plus sur GPT-3.5); (2) `commands.py` corrige une incompatibilité de l'ancienne gestion du tokenizer; (3) `coders/base_coder.py` corrige le plantage du streaming `TypeError: sequence item 0: expected str instance, OpenAIObject found` (Mistral envoie `delta.content` sous forme de **liste d'objets**; Aider 0.12 attend une chaîne; le patch aplatit les listes en texte).

**Installation**: suivre les etapes 1 a 5 ci-dessus (Python 3.8.10 -> `pip install aider-chat==0.12.0` -> variables `MISTRAL_API_KEY`/`OPENAI_API_KEY`/`OPENAI_API_BASE=https://api.mistral.ai/v1` -> `install-aider-mistral.bat` -> test avec `aider --model mistral-large-latest --no-git`).

**Rappel important**: le programme "Aider 0.12" **réécrit les fichiers en entier**. Commitez toujours dans votre gestionnaire de versions (SVN/Git) **avant** chaque session de travail avec Mistral.ai (pour pouvoir faire une réversion du code source par SVN/Git si d'aventure la relecture du diff constaté par SVN/Git desdits codes sources modifiés via le CRUD effectué localement sur votre disque dur par la suite logicielle "Aider sous DOS localement + Mistral.ai réfléchissant dans le lointain", est une relecture qui s'avère être une diff illogique à commettre dans le serveur/système de gestion de versions de fichiers (SVN/Git) que vous utilisez localement).
