# Deployment (Railway)

The app runs on Railway in the project `owndesign`, deployed from the user's fork `ofra-mt/OwnDesign`.
Railway deploys a branch on every push to it: each service has a GitHub deploy trigger (`dev` and `main`) with
wait-for-CI off, since CI in the fork fails without its Supabase secrets. The Railway GitHub app needs access to
this repository (GitHub, Settings, Applications).

| Environment | Branch | Frontend | Backend |
|---|---|---|---|
| `dev` | `dev` | https://frontend-dev-4c939ea2.up.railway.app | https://backend-dev-302b3ea9.up.railway.app |
| `production` | `main` | https://frontend-production-649dc80b.up.railway.app | https://backend-production-a10d4cd0.up.railway.app |

## Services

- **backend**: root directory `/backend`. Railpack builds it from `uv.lock`. Start command
  `uvicorn app.main:app --host 0.0.0.0 --port $PORT`, healthcheck `/health`.
- **frontend**: root directory `/frontend`, built from `frontend/Dockerfile` (nginx:alpine). Only the HTML pages,
  `css/`, `img/`, `js/` and `vendor/` are copied. Healthcheck `/health` (nginx answers it directly).
  nginx serves `.mjs` as `text/javascript`: its default types lack it, and onnxruntime-web on `walk.html` loads one
  as a module.

Build and deploy settings live on the Railway services, not in the repository. Railway marks `railway.toml` as
deprecated and reads it only from the repo root, so the repo has none (commit `e86c5dd`).

## Frontend config at runtime

`frontend/js/config.js` is git-ignored, so a build from GitHub does not have it. At container start,
`frontend/docker/40-config.sh` writes it from `frontend/docker/config.js.template` with `envsubst`. Only the three
named variables are substituted. If one is missing, the container refuses to start. Local development is
unchanged: `config.js` is written by hand from `config.example.js`.

## Variables (names only; values are in Railway)

| Service | Variables |
|---|---|
| backend | `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`, `OPENAI_API_KEY`, `OPENAI_MODEL`, `ALLOWED_ORIGINS` = `https://${{frontend.RAILWAY_PUBLIC_DOMAIN}}` |
| frontend | `API_URL` = `https://${{backend.RAILWAY_PUBLIC_DOMAIN}}`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` |

- The secret key and the OpenAI key go on the backend only. Never put them on the frontend.
- `OPENAI_API_KEY` exists on the backend with an empty value, so the AI consultant answers 503. The owner enters
  the key (and any other key) by hand in Railway.
- Both environments use the same Supabase project ([decisions](decisions.md)).

## Supabase Auth

Redirect URLs hold `auth.html` of both frontends (dev and production) next to the localhost ones. Email sign-in
uses `emailRedirectTo: location.href` (`frontend/js/pages/auth.js`); Supabase ignores the query string when it
matches. A new frontend domain needs its `auth.html` added there.
