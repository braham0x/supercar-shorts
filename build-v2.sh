#!/bin/bash
# Revnox Short 1 v2 — Bentley Continental GT, 40-60s cinematic rebuild
# Sources (all frame-verified real Bentley Continental GT, launch-pack.md §3b):
#   garage  = am-garage-headlights.mp4  18.32s vertical 1440x2560
#   wash    = bentley-wash.mp4         12.84s 3840x2160 landscape
#   rain    = bentley-rain.mp4         29.96s 1920x1080 60fps landscape
#   interior= am-interior.mp4          5.57s vertical 2160x3840
# Music: Mixkit "Billy the Kid" by Arulo, 1:45, Stock Music Free License
#   (free for commercial web video, no attribution required)
#   ~/workspace/supercar-shorts/music/mixkit-billy-the-kid-arulo.mp3
# Excludes bentley-pullout.mp4 (classic Bentley, NOT a Continental GT).
set -e
cd ~/workspace/supercar-shorts
F=footage
W=clips/v2work
mkdir -p "$W"
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
GRADE="eq=contrast=1.08:saturation=1.12:brightness=-0.03"

# zoompan: slow push-in 1.00 -> ~1.12 over the segment (on = output frame no.)
# fps=30 FIRST: zoompan outputs d frames per input frame, so a 60fps source
# would double in length without it (v2 take 1 bug: rain 12s became 24s,
# interior 5.5s became 11s, and the final garage close was truncated off).
ZP="fps=30,zoompan=z='min(1+0.0009*on,1.12)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=720x1280:fps=30"

# seg1: garage hook 0-8s, headlights in the dark
ffmpeg -y -v error -ss 0 -t 8 -i "$F/am-garage-headlights.mp4" \
  -vf "scale=720:1280,$GRADE,$ZP" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/seg1.mp4"
# seg2: wash 0-12s, left crop (car front), 9:16
ffmpeg -y -v error -ss 0 -t 12 -i "$F/bentley-wash.mp4" \
  -vf "crop=1215:2160:200:0,scale=720:1280,$GRADE,$ZP" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/seg2.mp4"
# seg3: rain 6-14s (8s — the rain shot is a static parked car, keep it short)
ffmpeg -y -v error -ss 6 -t 8 -i "$F/bentley-rain.mp4" \
  -vf "crop=607:1080:656:0,scale=720:1280,$GRADE,$ZP" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/seg3.mp4"
# seg4: interior 0-5.5s
ffmpeg -y -v error -ss 0 -t 5.5 -i "$F/am-interior.mp4" \
  -vf "scale=720:1280,$GRADE,$ZP" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/seg4.mp4"
# seg5: garage close 10.3-18.3s
ffmpeg -y -v error -ss 10.3 -t 8 -i "$F/am-garage-headlights.mp4" \
  -vf "scale=720:1280,$GRADE,$ZP" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/seg5.mp4"

# concat video + music (first 41.5s of track, fade out last 2s), small text t=0.5-5s only
printf "file '%s/seg1.mp4'\nfile '%s/seg2.mp4'\nfile '%s/seg3.mp4'\nfile '%s/seg4.mp4'\nfile '%s/seg5.mp4'\n" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" > "$W/concat.txt"
ffmpeg -y -v error -f concat -safe 0 -i "$W/concat.txt" -i music/mixkit-billy-the-kid-arulo.mp3 \
  -filter_complex "[0:v]drawtext=fontfile=$FONT:text='Bentley Continental GT':fontsize=28:fontcolor=white:borderw=2:bordercolor=black:x=(w-text_w)/2:y=h-140:enable='between(t,0.5,5)'[v];[1:a]atrim=0:41.5,afade=t=out:st=39.5:d=2,volume=0.9[a]" \
  -map "[v]" -map "[a]" -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -b:a 160k -t 41.5 \
  clips/revnox-01-bentley-v2.mp4
ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,width,height,r_frame_rate -of default=noprint_wrappers=1 clips/revnox-01-bentley-v2.mp4
echo BUILD_DONE
