#!/bin/bash
# Revnox Short 2 v2 — Aston Martin Vantage, CINEMATIC rebuild
# Why: v1 (16.5s, silent, blurred-fill letterbox, 2 slow shots) is the exact style
# Braham rejected in Short 1 v1: "No cinematic edits, no sound... too boring".
# v2: 9 shots, fast zoom punches, 2 speed ramps, grade + vignette, same Mixkit
# track Braham liked ("Billy the Kid" by Arulo, ~74.5 BPM, beat = 0.805s).
# Sources are only 16.5s total (emblem 6.24s + parked Vantage 10.24s, both
# landscape 1920x1080), so honest max is ~24s via slow-mo + re-crops.
# A 40-60s cut needs more Aston footage. Do NOT post without Braham's verdict.
set -e
cd ~/workspace/supercar-shorts
F=footage
W=clips/v2work-aston
mkdir -p "$W"
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
GRADE="eq=contrast=1.12:saturation=1.15:brightness=-0.04,vignette=PI/5"
ZP="fps=30,zoompan=z='min(1+0.005*on,1.20)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=720x1280:fps=30"
# landscape -> vertical centre crop, then grade + zoom punch
VC="crop=607:1080:656:0,scale=720:1280,$GRADE,$ZP"

mk() { # $1=seg $2=src $3=ss $4=dur $5=vf
  ffmpeg -y -v error -ss "$3" -t "$4" -i "$F/$2" -vf "$5" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/$1.mp4"
}
mk_slow() { # $1=seg $2=src $3=ss $4=dur $5=setpts $6=vf
  ffmpeg -y -v error -ss "$3" -t "$4" -i "$F/$2" -vf "$6,fps=30,setpts=$5*PTS,$ZP" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/$1.mp4"
}

# 1 emblem wide, 4 beats (3.22s), src 0-3.22
mk s01 am-emblem.mp4 0 3.22 "$VC"
# 2 emblem badge tight, 2 beats (1.61s), src 3.22-4.83
mk s02 am-emblem.mp4 3.22 1.61 "crop=400:711:760:180,scale=720:1280,$GRADE,$ZP"
# 3 emblem SLOW-MO 0.75x, 1.88s, src 4.83-6.24 (1.41s)
mk_slow s03 am-emblem.mp4 4.83 1.41 1.333 "$VC"
# 4 Vantage wide, 4 beats (3.22s), src 0-3.22
mk s04 am-vantage-drive.mp4 0 3.22 "$VC"
# 5 Vantage front, left-shifted crop, 2 beats (1.61s), src 3.22-4.83
mk s05 am-vantage-drive.mp4 3.22 1.61 "crop=607:1080:400:0,scale=720:1280,$GRADE,$ZP"
# 6 Vantage SLOW-MO 0.8x, 4.52s, src 4.83-8.45 (3.62s)
mk_slow s06 am-vantage-drive.mp4 4.83 3.62 1.25 "$VC"
# 7 Vantage FAST 1.5x, 1.19s, src 8.45-10.24 (1.79s)
mk_slow s07 am-vantage-drive.mp4 8.45 1.79 0.667 "$VC"
# 8 emblem re-crop (right-shifted = different shot), 4 beats (3.22s), src 0-3.22
mk s08 am-emblem.mp4 0 3.22 "crop=607:1080:900:0,scale=720:1280,$GRADE,$ZP"
# 9 Vantage closing SLOW-MO 0.55x, 3.25s, src 8.45-10.24 (1.79s)
mk_slow s09 am-vantage-drive.mp4 8.45 1.79 1.818 "$VC"

printf "file '%s/s01.mp4'\nfile '%s/s02.mp4'\nfile '%s/s03.mp4'\nfile '%s/s04.mp4'\nfile '%s/s05.mp4'\nfile '%s/s06.mp4'\nfile '%s/s07.mp4'\nfile '%s/s08.mp4'\nfile '%s/s09.mp4'\n" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" > "$W/concat.txt"
# total = 3.22+1.61+1.88+3.22+1.61+4.52+1.19+3.22+3.25 = 23.72s
ffmpeg -y -v error -f concat -safe 0 -i "$W/concat.txt" -i music/mixkit-billy-the-kid-arulo.mp3 \
  -filter_complex "[0:v]drawtext=fontfile=$FONT:text='Aston Martin Vantage':fontsize=28:fontcolor=white:borderw=2:bordercolor=black:x=(w-text_w)/2:y=h-140:enable='between(t,0.5,5)'[v];[1:a]atrim=0:23.72,afade=t=out:st=21.72:d=2,volume=0.9[a]" \
  -map "[v]" -map "[a]" -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -b:a 160k -t 23.72 \
  clips/revnox-02-aston-martin-vantage-v2.mp4
ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,width,height,r_frame_rate -of default=noprint_wrappers=1 clips/revnox-02-aston-martin-vantage-v2.mp4
echo BUILD_DONE
