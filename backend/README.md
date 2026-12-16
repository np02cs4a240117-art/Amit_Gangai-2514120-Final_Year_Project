# Joggie Fitness API

## Run locally on Windows

From the `backend` directory:

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
fastapi dev main.py
```

Open `http://127.0.0.1:8000/docs` for the interactive API docs or
`http://127.0.0.1:8000/health` for the health check.
