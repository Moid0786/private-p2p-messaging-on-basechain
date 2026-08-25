# Basechain P2P Chat

[![Deploy Signaling Server to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy)

A private, end-to-end encrypted peer-to-peer messaging app. Identity is tied
to a wallet on **Base** (Ethereum L2) — you sign in with your wallet, and
messages travel directly between browsers over WebRTC. A tiny signaling
server only helps two peers find each other; it never sees message content.

## How it works

1. **Identity** — Connect your wallet (MetaMask, Coinbase Wallet, etc.) on
   the Base network and sign a one-time message. That signature lets us
   recover your public key, which becomes your encryption key.
2. **Key exchange** — Share your public key with the person you want to
   chat with (copy/paste it, send it any way you like — it's not secret).
3. **Connect** — Enter their Peer ID (derived from their wallet address) to
   open a direct WebRTC data channel.
4. **Chat** — Every message is encrypted with the recipient's public key
   (ECIES over secp256k1, the same curve Ethereum uses) before it ever
   leaves your browser, and decrypted locally on the other end. The
   signaling server and any relay only ever see ciphertext.

No message is ever stored on a server. If both peers close their tabs, the
conversation is gone unless you've saved it locally.

## Project layout

```
basechain-p2p-chat/
├── client/          # Static front-end (open directly or serve with any static server)
│   ├── index.html
│   ├── style.css
│   └── app.js
├── server/          # Minimal WebRTC signaling relay (Node + Socket.IO)
│   ├── index.js
│   └── package.json
└── README.md
```

## Running it locally

### 1. Start the signaling server

```bash
cd server
npm install
npm start
# listening on http://localhost:4000
```

### 2. Open the client

```bash
cd client
npx serve .
# or just open index.html in a browser
```

Open the client in two different browser tabs/profiles (or two devices) to
simulate two users, connect a wallet in each, and chat.

### 3. Configure Base network in your wallet (if not already)

- Network name: `Base`
- RPC URL: `https://mainnet.base.org` (or `https://sepolia.base.org` for testnet)
- Chain ID: `8453` (Base Mainnet) / `84532` (Base Sepolia)
- Currency symbol: `ETH`
- Block explorer: `https://basescan.org`

The app only uses the wallet connection to sign an identity message — it
does not send any transactions.

## One-click publish to GitHub (repo + live site)

This project comes with a `publish.sh` script that creates the GitHub repo,
pushes the code, and turns on GitHub Pages — all in one run.

**One-time setup** (only needed once, ever):
1. Install the GitHub CLI: https://cli.github.com
2. Run `gh auth login` and follow the prompts (pick GitHub.com → HTTPS →
   login with browser).

**Every time you want to publish/update:**
- macOS: double-click `publish.command`
- Any OS with a terminal: `./publish.sh`

The script will:
1. Create the GitHub repo (public, named `basechain-p2p-chat`) if it doesn't
   exist yet, or push updates if it does.
2. Turn on GitHub Pages, which triggers the included GitHub Actions workflow
   (`.github/workflows/deploy.yml`) to publish the `client/` folder.
3. Print your live URL, typically:
   `https://<your-github-username>.github.io/basechain-p2p-chat/`

If you'd rather do it manually:

```bash
cd basechain-p2p-chat
git init
git add .
git commit -m "Initial commit: Base wallet-authenticated P2P encrypted chat"
git branch -M main
gh repo create basechain-p2p-chat --public --source=. --remote=origin --push
```

GitHub Pages only serves static files, so it can host `client/` — but the
signaling server (`server/`) still needs to run somewhere separately (see
below).

## Deploying the signaling server

Click the **"Deploy to Render"** button at the top of this README — it reads
`render.yaml` and spins up the signaling server for you automatically
(free tier). Once it's live, copy the Render URL (e.g.
`https://basechain-p2p-chat-signaling.onrender.com`) and set it as
`SIGNALING_SERVER_URL` at the top of `client/app.js`, then re-run
`publish.sh` to push the update.

Any other Node host works too (Railway, Fly.io, a small VPS) — just run
`npm start` in `server/`.

## Security notes

- This is an MVP, not audited. Don't use it for anything high-stakes as-is.
- The signaling server facilitates connection setup only (WebRTC offer/answer/ICE
  candidates) — it cannot read message content.
- Public keys are recovered from a wallet signature (`personal_sign`), the
  same mechanism used for "Sign-In with Ethereum" — no private key ever
  leaves the wallet.
- Consider adding message authentication (signing each message) as a next
  step to prevent tampering by a malicious relay.

## License

MIT — see `LICENSE`.
