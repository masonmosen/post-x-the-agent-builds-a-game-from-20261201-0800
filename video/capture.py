#!/usr/bin/env python3
"""Record the video's scenes with headless Chromium.

Text scenes are recorded live at 1920x1080 (prompt, work, title). The game
scene is captured deterministically instead: this VM's software compositor
presents new frames too slowly for a smooth real-time recording, so the
game is driven one rendered frame at a time (?auto=1&drive=1) and each
frame is screenshotted — same game, same autopilot, just stepped instead
of wall-clocked — then joined at 24 fps by assemble.sh.
"""
import sys
import time
from pathlib import Path
from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
OUT = Path("/tmp/postx/work/vid")
FRAMES = Path("/tmp/postx/work/frames")
OUT.mkdir(parents=True, exist_ok=True)
FRAMES.mkdir(parents=True, exist_ok=True)

# (name, url, seconds to record)
SCENES = [
    ("prompt", f"file://{HERE}/scene.html#prompt", 6.4),
    ("work", f"file://{HERE}/scene.html#work", 10.4),
    ("title", f"file://{HERE}/scene.html#title", 3.9),
]

GAME_FPS = 24
GAME_SECONDS = 16


def capture_game(browser) -> None:
    """Drive the real game one frame at a time, screenshotting each."""
    ctx = browser.new_context(viewport={"width": 1920, "height": 1080})
    page = ctx.new_page()
    page.goto(f"file://{REPO}/game/index.html?auto=1&drive=1")
    page.wait_for_timeout(400)
    t0 = page.evaluate("() => performance.now()")
    n = GAME_FPS * GAME_SECONDS
    for i in range(n):
        page.evaluate(f"() => window.__neon.frame({t0 + i * 1000 / GAME_FPS})")
        page.screenshot(path=str(FRAMES / f"game_{i:04d}.png"))
        if i % 48 == 0:
            s = page.evaluate("() => ({score: window.__neon.score, alive: window.__neon.alive, steps: window.__neon.steps})")
            print(f"game frame {i}/{n} score={s['score']} alive={s['alive']} steps={s['steps']}")
    ctx.close()
    print(f"game: {n} frames in {FRAMES}")


def main() -> int:
    with sync_playwright() as p:
        browser = p.chromium.launch(args=["--no-sandbox", "--autoplay-policy=no-user-gesture-required"])
        for name, url, seconds in SCENES:
            ctx = browser.new_context(
                viewport={"width": 1920, "height": 1080},
                record_video_dir=str(OUT),
                record_video_size={"width": 1920, "height": 1080},
            )
            page = ctx.new_page()
            page.goto(url)
            page.wait_for_timeout(400)
            time.sleep(seconds)
            video = page.video
            ctx.close()
            if video is not None:
                src = Path(video.path())
                dst = OUT / f"{name}.webm"
                src.replace(dst)
                print(f"{name}: {dst} ({dst.stat().st_size} bytes)")
        capture_game(browser)
        browser.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
