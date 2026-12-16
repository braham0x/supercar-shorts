#!/bin/bash
set -e
cd ~/workspace/supercar-shorts
W=~/workspace/proactivity/revnox-v3/work; mkdir -p "$W"
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
G="eq=contrast=1.18:saturation=1.2:brightness=-0.08,vignette=PI/4.5"
mk(){ ffmpeg -y -v error -ss "$2" -t "$3" -i footage/lamborghini-01.mp4 -vf "$4" -an -c:v libx264 -pix_fmt yuv420p -r 30 "$W/$1.mp4"; }
# opening hook 2.5s distant approach, dark
mk s0 4.7 2.5 "scale=720:1280,$G"
# countdown 3-2-1, tightening crops, 0.8s each
mk s1 7.0 0.8 "scale=720:1280,$G"
mk s2 7.8 0.8 "crop=540:960:90:160,scale=720:1280,$G"
mk s3 8.6 0.8 "crop=450:800:180:240,scale=720:1280,$G"
# payoff pass slowed slightly 1.2s src -> 1.5s
mk s4 9.2 1.2 "scale=720:1280,$G,setpts=1.25*PTS,fps=30"
# freeze frame 2.0s slow zoom
ffmpeg -y -v error -ss 10.2 -i footage/lamborghini-01.mp4 -frames:v 1 "$W/freeze.jpg"
ffmpeg -y -v error -loop 1 -t 2.0 -i "$W/freeze.jpg" -vf "scale=720:1280,$G,zoompan=z='min(1+0.0015*on,1.09)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=60:s=720x1280:fps=30" -an -c:v libx264 -pix_fmt yuv420p -r 30 "$W/s5.mp4"
printf "file '%s/s0.mp4'\nfile '%s/s1.mp4'\nfile '%s/s2.mp4'\nfile '%s/s3.mp4'\nfile '%s/s4.mp4'\nfile '%s/s5.mp4'\n" "$W" "$W" "$W" "$W" "$W" "$W" > "$W/concat.txt"
# total 2.5+0.8*3+1.5+2.0 = 8.4s
ffmpeg -y -v error -f concat -safe 0 -i "$W/concat.txt" -i music/mixkit-thunder-arulo.mp3 -filter_complex "
[0:v]drawtext=fontfile=$FONT:text='SUPER CAR?':fontsize=64:fontcolor=white:borderw=4:bordercolor=black:x=(w-text_w)/2:y=90:enable='between(t,0,4.9)',
drawtext=fontfile=$FONT:text='3':fontsize=150:fontcolor=white:borderw=6:bordercolor=black:x=(w-text_w)/2:y=(h-text_h)/2:enable='between(t,2.5,3.3)',
drawtext=fontfile=$FONT:text='2':fontsize=150:fontcolor=white:borderw=6:bordercolor=black:x=(w-text_w)/2:y=(h-text_h)/2:enable='between(t,3.3,4.1)',
drawtext=fontfile=$FONT:text='1':fontsize=150:fontcolor=white:borderw=6:bordercolor=black:x=(w-text_w)/2:y=(h-text_h)/2:enable='between(t,4.1,4.9)',
drawtext=fontfile=$FONT:text='SUPER ROCKET':fontsize=64:fontcolor=yellow:borderw=4:bordercolor=black:x=(w-text_w)/2:y=90:enable='between(t,4.9,8.4)',
drawtext=fontfile=$FONT:text='☠':fontsize=90:fontcolor=white:borderw=4:bordercolor=black:x=(w-text_w)/2:y=170:enable='between(t,6.4,8.4)',
drawtext=fontfile=$FONT:text='@RevnoxRPM':fontsize=26:fontcolor=white@0.85:borderw=2:bordercolor=black:x=(w-text_w)/2:y=h-70[v];
[1:a]atrim=0:8.4,afade=t=out:st=7.4:d=1,volume=0.95[a]" -map "[v]" -map "[a]" -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -b:a 160k -t 8.4 ~/workspace/proactivity/revnox-v3/revnox-lambo-v3.mp4
ffprobe -v error -show_entries format=duration,size -of default=noprint_wrappers=1 ~/workspace/proactivity/revnox-v3/revnox-lambo-v3.mp4
ffmpeg -y -v error -i ~/workspace/proactivity/revnox-v3/revnox-lambo-v3.mp4 -vf "fps=1,scale=180:320,tile=9x1" -frames:v 1 ~/workspace/proactivity/revnox-v3/check-sheet.jpg
echo DONE
