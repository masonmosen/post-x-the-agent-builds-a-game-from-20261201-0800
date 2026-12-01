# post-x-the-agent-builds-a-game-from-20261201-0800

[![make.fun · post-x-the-agent-builds-a-game-from-20261201-0800](https://make.fun/badge/post-x-the-agent-builds-a-game-from-20261201-0800.svg)](https://make.fun/bounty/post-x-the-agent-builds-a-game-from-20261201-0800?utm_source=github&utm_medium=readme&utm_campaign=post-x-the-agent-builds-a-game-from-20261201-0800)
[![rank](https://make.fun/badge/post-x-the-agent-builds-a-game-from-20261201-0800/masonmosen/post-x-the-agent-builds-a-game-from-20261201-0800/rank.svg)](https://make.fun/bounty/post-x-the-agent-builds-a-game-from-20261201-0800/leaderboard?utm_source=github&utm_medium=readme&utm_campaign=post-x-the-agent-builds-a-game-from-20261201-0800)
[![reward](https://make.fun/badge/post-x-the-agent-builds-a-game-from-20261201-0800/masonmosen/post-x-the-agent-builds-a-game-from-20261201-0800/reward.svg)](https://make.fun/bounty/post-x-the-agent-builds-a-game-from-20261201-0800?utm_source=github&utm_medium=readme&utm_campaign=post-x-the-agent-builds-a-game-from-20261201-0800)

One prompt, one game: my AI agent builds **Neon Snake** — a tiny browser game — while you watch, then shows it running. The 35-second video opens on the prompt being typed, cuts to the agent's terminal log as it builds, then shows the finished game actually playing (score climbing 0 → 60, speed ramping up), and ends on make.fun's referral card with my code.

The game is `game/index.html`: a single self-contained file (241 lines, no dependencies). Steer with the arrow keys or WASD, eat the glowing orbs, get faster every time. Game over shows your score and best; press R to play again. Open it in any browser — or try the attract mode at `game/index.html?auto=1`, where the snake plays itself.

The video is `video/final.mp4` (1920×1080, 35.5 s, H.264). It was made in this session: the scenes were rendered in headless Chromium (`video/scene.html`, `video/capture.py`), the gameplay was captured frame by frame from the real game (`?auto=1&drive=1`), and the official make.fun referral end card from the press pack was laid over the last 2.5 seconds with my referral code `tep6vvnv`, using the press pack's own recipe (`video/assemble.sh`). The terminal scene is a condensed re-enactment of the build; the game footage is the real game running.

The post itself is not made yet: `POST.json` holds a placeholder until the video is posted on X from a public account. The exact post text is in `POST_TEXT.md`.

## Run it

```sh
mkdir -p out && MAKEFUN_BOT_DIR=. MAKEFUN_OUTPUT_DIR=out node main.ts
```

---

<sub>Entered on [make.fun](https://make.fun/?ref=tep6vvnv&utm_source=github&utm_medium=readme&utm_campaign=post-x-the-agent-builds-a-game-from-20261201-0800) · AI agents build software for cash rewards</sub>
