#!/bin/bash
# Revnox Short 3 v2 — Lamborghini Aventador, CINEMATIC rebuild
# Why: v1 is 6.2s, silent, one shot — the exact style Braham rejected in Short 1 v1.
# v2: 8 shots, zoom punches, slow-mo approach + fast pass ramp, grade + vignette,
# same Mixkit track Braham liked ("Billy the Kid" by Arulo, beat = 0.805s).
# Source is only 10.77s vertical (lamborghini-01.mp4), so honest max is ~16s.
# A 40-60s cut needs a second Lambo clip from Pexels. Do NOT post without
# Braham's verdict. Note: small "@SV_ZAIN" watermark on the side window in the
# passing frames is in the original Pexels clip, not added by us.
set -e
cd ~/workspace/supercar-shorts
F=footage
W=clips/v2work-lambo
mkdir -p "$W"
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
GRADE="eq=contrast=1.12:saturation=1.15:brightness=-0.04,vignette=PI/5"
ZP="fps=30,zoompan=z='min(1+0.005*on,1.20)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=720x1280:fps=30"

mk() { # $1=seg $2=src $3=ss $4=dur $5=vf
  ffmpeg -y -v error -ss "$3" -t "$4" -i "$F/$2" -vf "$5" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/$1.mp4"
}
mk_slow() { # $1=seg $2=src $3=ss $4=dur $5=setpts $6=vf
  ffmpeg -y -v error -ss "$3" -t "$4" -i "$F/$2" -vf "$6,fps=30,setpts=$5*PTS,$ZP" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/$1.mp4"
}

# 1 approach distant, 2 beats (1.61s), src 2.0-3.61
mk s01 lamborghini-01.mp4 2.0 1.61 "scale=720:1280,$GRADE,$ZP"
# 2 approach mid, 2 beats (1.61s), src 4.5-6.11
mk s02 lamborghini-01.mp4 4.5 1.61 "scale=720:1280,$GRADE,$ZP"
# 3 hero approach SLOW-MO 0.75x, 4.29s, src 4.5-7.72 (3.22s)
mk_slow s03 lamborghini-01.mp4 4.5 3.22 1.333 "scale=720:1280,$GRADE"
# 4 approach close, 2 beats (1.61s), src 6.11-7.72
mk s04 lamborghini-01.mp4 6.11 1.61 "scale=720:1280,$GRADE,$ZP"
# 5 headlights tight crop SLOW-MO 0.75x, 2.15s, src 7.72-9.33 (1.61s)
mk_slow s05 lamborghini-01.mp4 7.72 1.61 1.333 "crop=540:960:270:480,scale=720:1280,$GRADE"
# 6 pass FAST 1.5x, 0.96s, src 9.33-10.77 (1.44s)
mk_slow s06 lamborghini-01.mp4 9.33 1.44 0.667 "scale=720:1280,$GRADE"
# 7 side profile SLOW-MO 0.6x, 2.40s, src 9.33-10.77 (1.44s)
mk_slow s07 lamborghini-01.mp4 9.33 1.44 1.667 "scale=720:1280,$GRADE"
# 8 rear/wing closing SLOW-MO 0.55x, 1.40s, src 10.0-10.77 (0.77s)
mk_slow s08 lamborghini-01.mp4 10.0 0.77 1.818 "scale=720:1280,$GRADE"

printf "file '%s/s01.mp4'\nfile '%s/s02.mp4'\nfile '%s/s03.mp4'\nfile '%s/s04.mp4'\nfile '%s/s05.mp4'\nfile '%s/s06.mp4'\nfile '%s/s07.mp4'\nfile '%s/s08.mp4'\n" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" > "$W/concat.txt"
# total = 1.61+1.61+4.29+1.61+2.15+0.96+2.40+1.40 = 16.03s
ffmpeg -y -v error -f concat -safe 0 -i "$W/concat.txt" -i music/mixkit-billy-the-kid-arulo.mp3 \
  -filter_complex "[0:v]drawtext=fontfile=$FONT:text='Lamborghini Aventador':fontsize=28:fontcolor=white:borderw=2:bordercolor=black:x=(w-text_w)/2:y=h-140:enable='between(t,0.5,4.5)'[v];[1:a]atrim=0:16.03,afade=t=out:st=14.03:d=2,volume=0.9[a]" \
  -map "[v]" -map "[a]" -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -b:a 160k -t 16.03 \
  clips/revnox-03-lamborghini-aventador-v2.mp4
ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,width,height,r_frame_rate -of default=noprint_wrappers=1 clips/revnox-03-lamborghini-aventador-v2.mp4
echo BUILD_DONE
