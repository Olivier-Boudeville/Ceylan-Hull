#!/bin/sh

# Copyright (C) 2024-2027 Olivier Boudeville
#
# Author: Olivier Boudeville [olivier (dot) boudeville (at) esperide (dot) com]
#
# This file is part of the Ceylan-Hull toolbox (see http://hull.esperide.org).

suffix="-1080p"

help_short_opt="-h"
help_long_opt="--help"

usage="Usage: $(basename $0) VIDEO_PATH: transcodes the specified video file (typically a high-resolution MKV file) into a 1080p only one (i.e. Full HD, 1920x1080 pixels; refer to https://en.wikipedia.org/wiki/1080p for more information).

Not meant to reduce the size of the video, but to allow its reading by limited players (e.g. ancient set-top boxes that would otherwise stutter).
The specified video file will not be altered or removed.
The transcoding will try to preserve subtitles, chapters and metadata will be made, and CPU consumption will be limited.

Example: '$(basename $0) foo.mkv' will generate a 'foo${suffix}.mkv' file in the same directory."

if [ $# -eq 0 ]; then

	echo "  Error, no argument specified.
${usage}" 1>&2

	exit 5

fi

if [ "$1" = "${help_short_opt}" ] || [ "$1" = "${help_long_opt}" ]; then

	echo "${usage}"

	exit

fi


source="$1"
shift

if [ ! $# -eq 0 ]; then

	echo "  Error, at least one extra argument specified.
${usage}" 1>&2

	exit 8

fi

if [ ! -e "${source}" ]; then

	echo "  Error, the specified video source file, '${source}', does not exist.
${usage}" 1>&2

	exit 10

fi


target="${source%.*}${suffix}.${source##*.}"

ffmpeg_exec="$(which ffmpeg 2>/dev/null)"

if [ ! -x "${ffmpeg_exec}" ]; then

	echo "  Error, no ffmpeg executable found." 1>&2

	exit 15

fi


echo "  Transcoding '${source}' to a 1080p '${target}'..."

# Basic:
encoder="libx264 -preset veryfast -crf 24"

#subtitle_opt="-c:s mov_text"

# Keep (safer):
subtitle_opt="-c:s copy"


# MP4/MOV, not for MKV: -movflags +faststart

# If a recent enough nvidia card is available:
#encoder="h264_nvenc -preset p5 -cq 24"

# Only 2 CPU cores:
# (or systemd-run --scope -p CPUQuota=50%)
#taskset -c 0,1
#systemd-run --scope -p CPUQuota=50%

# Better than -loglevel info:
taskset -c 0,1 "${ffmpeg_exec}" -v quiet -stats  -i "${source}" -vf 'scale=1920:1080:force_original_aspect_ratio=decrease:force_divisible_by=2' -c:v ${encoder} -profile:v main -level 4.1 -pix_fmt yuv420p -c:a aac -b:a 128k -ac 2 -map 0:v:0 -map 0:a? -map 0:s? -map_metadata 0 -map_chapters 0 -y ${subtitle_opt} "${target}"
