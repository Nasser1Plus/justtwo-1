# JustTwo — Railway deployment bundle

This bundle builds the supplied JustTwo app with the root Dockerfile. It also updates client-IP detection to use Railway's documented `X-Real-IP` header when `TRUST_PROXY=proxy` is set.

## 1. Create Railway services

Create a Railway project, then add managed PostgreSQL and Redis services. Keep both databases private and in the same project/environment as the app.

## 2. Create the app service

Push the contents of this folder (the root `Dockerfile`, `railway.json`, and `justtwo.tar.gz`) to the root of a GitHub repository, then connect that repository to a Railway service. Railway will build using the root Dockerfile.

## 3. App service variables

Set these in the app service's Variables tab:

- `NODE_ENV=production`
- `PORT=3000`
- `APP_SECRET=` a unique random secret of at least 32 characters (use 48+ random bytes)
- `PUBLIC_ORIGIN=https://temporary.invalid` for the first deployment only; replace it after generating the Railway domain with the exact `https://<your-domain>` origin, with no trailing slash.
- `DATABASE_URL` as a Railway reference to the PostgreSQL service's `DATABASE_URL`.
- `REDIS_URL` as a Railway reference to the Redis service's `REDIS_URL`.
- `TRUST_PROXY=proxy`
- `CONTACT_EMAIL=` an email address for the site's contact page
- `OPERATOR_NAME=` the public operator/site name
- `GRACE_MS=12000`

Do not commit `.env`, passwords, or secret values to GitHub.

## 4. Generate the domain

After the first deployment, open the app service's Settings → Networking → Generate Domain. Copy the generated domain and set `PUBLIC_ORIGIN` to `https://<generated-domain>`, then redeploy. Railway provisions HTTPS automatically for its generated domain.

## 5. Create the administrator

Once the app is running, run this inside the deployed app container using Railway SSH:

`ADMIN_PASSWORD='use-a-long-unique-password' node scripts/create-admin.js owner admin`

The password must be at least 12 characters. This creates/updates username `owner` with the `admin` role. Do not leave the password in a committed file.

## 6. Verify

Open `https://<generated-domain>/healthz`; it should return `ok`. Then test the home page, create a chat session, WebSocket chat, games, and `/admin`.

Railway supports WebSocket upgrades over the generated HTTPS domain. Keep the app at one replica initially; the app's README describes its Redis/PostgreSQL-backed multi-instance design, but validate the first deployment before scaling.
