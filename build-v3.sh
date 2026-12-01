#!/bin/bash
# Revnox Short 1 v3 — Bentley Continental GT, CINEMATIC rebuild
# Braham on v2 (2026-11-28): "Like the sound but there's no cinematic edits in it"
# v2's flaw: 5 long shots, slow 1.00->1.12 push. v3: 14 shots, fast zoom PUNCHES,
# 2 speed ramps (wash spray 0.75x slow-mo, rain 1.5x fast), stronger grade + vignette.
# Cuts land on the music beat grid (Mixkit "Billy the Kid" ~74.5 BPM, beat = 0.805s;
# shots are 2 beats = 1.61s, 4 beats = 3.22s, 6 beats = 4.83s).
# Same footage (all frame-verified Continental GT), same music (he likes the sound).
set -e
cd ~/workspace/supercar-shorts
F=footage
W=clips/v3work
mkdir -p "$W"
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
GRADE="eq=contrast=1.12:saturation=1.15:brightness=-0.04,vignette=PI/5"
# fast zoom punch: 1.00 -> 1.20 in ~1.3s, then hold
ZP="fps=30,zoompan=z='min(1+0.005*on,1.20)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=720x1280:fps=30"

mk() { # $1=seg $2=src $3=ss $4=dur $5=vf
  ffmpeg -y -v error -ss "$3" -t "$4" -i "$F/$2" -vf "$5" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/$1.mp4"
}
mk_slow() { # $1=seg $2=src $3=ss $4=dur $5=setpts multiplier (1.333 = 0.75x slow-mo, 0.667 = 1.5x fast) $6=vf
  ffmpeg -y -v error -ss "$3" -t "$4" -i "$F/$2" -vf "$6,fps=30,setpts=$5*PTS,$ZP" -c:v libx264 -pix_fmt yuv420p -r 30 "$W/$1.mp4"
}

# 1  garage wide front, 4 beats (3.22s), src 0-3.22
mk s01 am-garage-headlights.mp4 0 3.22 "scale=720:1280,$GRADE,$ZP"
# 2  garage headlight tight, 2 beats (1.61s), src 3.22-4.83
mk s02 am-garage-headlights.mp4 3.22 1.61 "crop=720:1280:0:1280,scale=720:1280,$GRADE,$ZP"
# 3  wash front, 4 beats (3.22s), src 0-3.22
mk s03 bentley-wash.mp4 0 3.22 "crop=1215:2160:200:0,scale=720:1280,$GRADE,$ZP"
# 4  wash detail (headlight/grille), 2 beats (1.61s), src 3.22-4.83
mk s04 bentley-wash.mp4 3.22 1.61 "crop=800:1422:200:400,scale=720:1280,$GRADE,$ZP"
# 5  wash spray SLOW-MO 0.75x, 6 beats (4.83s), src 4.83-8.45 (3.62s)
mk_slow s05 bentley-wash.mp4 4.83 3.62 1.333 "crop=1215:2160:200:0,scale=720:1280,$GRADE"
# 6  rain front, 4 beats (3.22s), src 6-9.22
mk s06 bentley-rain.mp4 6 3.22 "crop=607:1080:656:0,scale=720:1280,$GRADE,$ZP"
# 7  rain wheel/side, 2 beats (1.61s), src 9.22-10.83
mk s07 bentley-rain.mp4 9.22 1.61 "crop=607:1080:400:0,scale=720:1280,$GRADE,$ZP"
# 8  rain FAST 1.5x, 4 beats (3.22s), src 10.83-15.66 (4.83s)
mk_slow s08 bentley-rain.mp4 10.83 4.83 0.667 "crop=607:1080:656:0,scale=720:1280,$GRADE"
# 9  interior wheel, 4 beats (3.22s), src 0-3.22
mk s09 am-interior.mp4 0 3.22 "scale=720:1280,$GRADE,$ZP"
# 10 interior dash, 2 beats (1.61s), src 3.22-4.83
mk s10 am-interior.mp4 3.22 1.61 "crop=1080:1920:300:1200,scale=720:1280,$GRADE,$ZP"
# 11 garage front, 4 beats (3.22s), src 10.3-13.52
mk s11 am-garage-headlights.mp4 10.3 3.22 "scale=720:1280,$GRADE,$ZP"
# 12 garage headlight tight, 4 beats (3.22s), src 13.52-16.74
mk s12 am-garage-headlights.mp4 13.52 3.22 "crop=720:1280:0:1280,scale=720:1280,$GRADE,$ZP"
# 13 garage medium crop, 6 beats (4.83s), src 6-10.83 (re-crop = different shot)
mk s13 am-garage-headlights.mp4 6 4.83 "crop=1152:2048:144:256,scale=720:1280,$GRADE,$ZP"
# 14 garage front SLOW-MO 0.55x closing hold, 2.86s, src 16.74-18.32 (1.58s)
mk_slow s14 am-garage-headlights.mp4 16.74 1.58 1.818 "scale=720:1280,$GRADE"

# concat + same music (first 41.5s, fade out last 2s), small text t=0.5-5s only
printf "file '%s/s01.mp4'\nfile '%s/s02.mp4'\nfile '%s/s03.mp4'\nfile '%s/s04.mp4'\nfile '%s/s05.mp4'\nfile '%s/s06.mp4'\nfile '%s/s07.mp4'\nfile '%s/s08.mp4'\nfile '%s/s09.mp4'\nfile '%s/s10.mp4'\nfile '%s/s11.mp4'\nfile '%s/s12.mp4'\nfile '%s/s13.mp4'\nfile '%s/s14.mp4'\n" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" "$PWD/$W" > "$W/concat.txt"
ffmpeg -y -v error -f concat -safe 0 -i "$W/concat.txt" -i music/mixkit-billy-the-kid-arulo.mp3 \
  -filter_complex "[0:v]drawtext=fontfile=$FONT:text='Bentley Continental GT':fontsize=28:fontcolor=white:borderw=2:bordercolor=black:x=(w-text_w)/2:y=h-140:enable='between(t,0.5,5)'[v];[1:a]atrim=0:41.5,afade=t=out:st=39.5:d=2,volume=0.9[a]" \
  -map "[v]" -map "[a]" -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -b:a 160k -t 41.5 \
  clips/revnox-01-bentley-v3.mp4
ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,width,height,r_frame_rate -of default=noprint_wrappers=1 clips/revnox-01-bentley-v3.mp4
echo BUILD_DONE
