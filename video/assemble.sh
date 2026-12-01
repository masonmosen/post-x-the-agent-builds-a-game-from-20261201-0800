#!/usr/bin/env bash
# Assemble the video: trim the recorded scenes, join them, then lay the
# official make.fun referral end card over the last 2.5 s with our own
# referral code typed into its field — the press pack's own recipe
# (https://make.fun/press/llms.txt, 16:9 numbers from the manifest).
# Usage: ./assemble.sh  (run from video/; assets in /tmp/postx/work)
set -euo pipefail
cd "$(dirname "$0")"

WORK=/tmp/postx/work
VID="$WORK/vid"
CARD="$WORK/makefun-card-16x9-transparent.webm"
FONT="$WORK/JetBrainsMono-Bold.ttf"
CODE=tep6vvnv

W=1920 H=1080 LEN=2.5 REST=1.433 CX=432 CY=694 CW=5 CH=77 MID=733 SIZE=62
HOLD=0

for f in "$VID/prompt.webm" "$VID/work.webm" "$VID/title.webm" "$CARD" "$FONT"; do
  [ -f "$f" ] || { echo "missing: $f" >&2; exit 1; }
done
[ -f "$WORK/frames/game_0000.png" ] || { echo "missing: $WORK/frames/game_0000.png" >&2; exit 1; }

norm() { # $1=in $2=start $3=dur $4=out — 1920x1080, 30 fps, yuv420p, silent
  ffmpeg -v error -y -ss "$2" -i "$1" -t "$3" \
    -vf "scale=$W:$H:force_original_aspect_ratio=increase,crop=$W:$H,setsar=1,fps=30,format=yuv420p" \
    -an -c:v libx264 -crf 18 -preset veryfast "$4"
}

norm "$VID/prompt.webm" 0    6.0  "$WORK/s_prompt.mp4"
norm "$VID/work.webm"   0    10.0 "$WORK/s_work.mp4"
# Game: deterministic frame sequence (24 fps, 16 s = 384 frames).
ffmpeg -v error -y -framerate 24 -i "$WORK/frames/game_%04d.png" \
  -vf "scale=$W:$H:force_original_aspect_ratio=increase,crop=$W:$H,setsar=1,fps=30,format=yuv420p" \
  -an -c:v libx264 -crf 18 -preset veryfast "$WORK/s_game.mp4"
norm "$VID/title.webm"  0    3.5  "$WORK/s_title.mp4"

printf "file '%s'\n" "$WORK/s_prompt.mp4" "$WORK/s_work.mp4" "$WORK/s_game.mp4" "$WORK/s_title.mp4" > "$WORK/concat.txt"
ffmpeg -v error -y -f concat -safe 0 -i "$WORK/concat.txt" -c copy "$WORK/clip.mp4"

D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$WORK/clip.mp4")
T=$(awk "BEGIN{print $D+$HOLD-$LEN}")
echo "clip duration: $D s; card starts at: $T s"

ffmpeg -v error -y -i "$WORK/clip.mp4" -c:v libvpx-vp9 -i "$CARD" -filter_complex "
[0:v]scale=$W:$H:force_original_aspect_ratio=increase,crop=$W:$H,setsar=1,fps=30,tpad=stop_mode=clone:stop_duration=$HOLD,format=yuva420p,split[clip][soft];
[soft]gblur=sigma=28,eq=saturation=0.35,fade=t=in:st=$T:d=0.8:alpha=1[soft];
[clip][soft]overlay[bg];
[1:v]format=yuva420p,setpts=PTS-STARTPTS+$T/TB[card];
[bg][card]overlay=eof_action=pass,
drawbox=x=$CX-2:y=$CY-2:w=$CW+4:h=$CH+4:color=white:t=fill:enable='gte(t,$T+$REST)',
drawtext=fontfile=$FONT:text=$CODE:fontsize=$SIZE:fontcolor=0x191419:x=$CX:y=$MID-(ascent-descent)/2:enable='gte(t,$T+$REST)'[v]" \
  -map '[v]' -map '0:a?' -c:v libx264 -pix_fmt yuv420p -crf 18 -c:a aac -movflags +faststart final.mp4

ffprobe -v error -show_entries format=duration,size -of default=noprint_wrappers=1 final.mp4
echo "wrote video/final.mp4"
