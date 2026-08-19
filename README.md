# Arc Ball

Mobile touch-friendly, portrait "jump upward" game. Vanilla HTML/CSS/JS, single file.

## Running it
Just open `index.html` (static file, no server needed). Can also be hosted directly on GitHub Pages, Netlify, Vercel, etc.

## Features
- Main menu, settings (sound on/off, night/day theme), pause menu
- Random platforms (static + moving), +1 score on each new platform landed
- Game over when the ball falls off the bottom of the screen
- Drag-to-move ball control, screen-edge wrap-around
- Web Audio API sound effects (no external audio assets)

## Wallet / Arc Testnet integration (REAL)
The game connects to a real browser wallet (MetaMask, Rabby, Coinbase Wallet, etc.) and sends a
**real, signed transaction** on Arc Testnet — not a simulation.

Network facts used (verified from docs.arc.io):

| Field | Value |
|---|---|
| Chain ID | `5042002` (`0x4cef52`) |
| RPC URL | `https://rpc.testnet.arc.io` |
| Native gas token | USDC (18 decimals) |
| Explorer | https://testnet.arcscan.app |
| Faucet | https://faucet.circle.com |
| Min base fee | ~160 Gwei (~$0.01/tx) |

When you tap "Save Score On-Chain":
1. The wallet connects via `window.ethereum` (with EIP-6963 discovery as a fallback), and Arc Testnet
   is added/selected automatically if needed.
2. The **highest score reached this session** is submitted (not just the last round's score) — so
   saving again after a worse run never overwrites a better one.
3. If `SCOREBOARD_CONTRACT_ADDRESS` is set (see below), it calls `submitScore(uint256)` on the
   `ScoreBoard.sol` contract.
4. Otherwise (default), it sends a small testnet-USDC fee transaction (~0.0001 USDC) to the
   configured fee address, with the score embedded in the transaction's calldata:
   ```
   SCORE_FEE_RECIPIENT = 0x85b6e8f426d189029c00c042930fb5561e8b22c3
   ```
   This is a real, verifiable on-chain transaction — no contract deployment required.
5. Once confirmed, the real `tx.hash` and an ArcScan link are shown.

### Reliability notes
- ethers.js is loaded from three CDNs in a row (cdnjs → jsdelivr → unpkg) so a single CDN
  outage doesn't break wallet connection.
- Wallet detection checks `window.ethereum` first, falls back to EIP-6963 announcements, and
  waits briefly for late-injecting wallets before giving up.
- On mobile browsers (which don't support extensions), connecting offers to open the page
  inside the MetaMask app's built-in browser instead via a deep link.

### Getting testnet USDC
If your wallet has no testnet USDC, the transaction will fail with "insufficient funds".
Get free testnet USDC from https://faucet.circle.com.

### Want a real on-chain leaderboard instead of calldata?
1. Open `ScoreBoard.sol` in [Remix](https://remix.ethereum.org).
2. Compile with Solidity 0.8.20+.
3. Deploy tab → "Injected Provider - MetaMask", wallet connected to Arc Testnet → Deploy
   (needs a small amount of testnet USDC for gas).
4. Copy the deployed contract address into `SCOREBOARD_CONTRACT_ADDRESS` in `index.html`
   (currently `null`).
5. Commit and push — Vercel redeploys automatically.

After that, every "Save Score" call writes directly to the contract, and you get a public,
queryable leaderboard via `recentEntries()` / `bestScoreOf(address)`.
