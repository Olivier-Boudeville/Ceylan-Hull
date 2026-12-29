#!/bin/sh

# Copyright (C) 2024-2027 Olivier Boudeville
#
# Author: Olivier Boudeville [olivier (dot) boudeville (at) esperide (dot) com]
#
# This file is part of the Ceylan-Hull toolbox (see http://hull.esperide.org).

help_short_opt="-h"
help_long_opt="--help"

rst_short_opt="-r"
rst_long_opt="--rst"

case_short_opt="-i"
case_long_opt="--ignore-case"

usage="Usage: $(basename $0) [${help_short_opt}|${help_long_opt}] [${rst_short_opt}|${rst_long_opt}] [${case_short_opt}|${case_long_opt}] PATTERN: locates the files whose name corresponds to the specified pattern, among the filesystem elements that are routinely scanned; returns only existing files, with the newly-modified ones listed first, each with a relevant color, human-readable sizes and full path, and with a pager.

Options:
 ${rst_short_opt} / ${rst_long_opt}: allows selecting only RST files (i.e. bearing the '.rst' extension)
 ${case_short_opt} / ${case_long_opt}: locates with no regard for case

We recommend defining an alias in one's shell initialisation, like: \"alias lo='locate.sh'\"."

# This is our version of locate; used to be a mere shell function.


if [ $# -eq 0 ]; then

	echo "  Error, no argument specified.
${usage}" 1>&2

	exit 5

fi

if [ "$1" = "${help_short_opt}" ] || [ "$1" = "${help_long_opt}" ]; then

	echo "${usage}"

	exit

fi


select_only_rst=1

if [ "$1" = "${rst_short_opt}" ] || [ "$1" = "${rst_long_opt}" ]; then

	#echo "(selecting only RST files)"

	select_only_rst=0

	shift

fi


ignore_case=1

if [ "$1" = "${case_short_opt}" ] || [ "$1" = "${case_long_opt}" ]; then

	#echo "(ignoring case)"

	ignore_case=0

	shift

fi


if [ ! $# -eq 1 ]; then

	echo "  Error, at least one extra argument specified.
${usage}" 1>&2

	exit 8

fi


locate="$(which locate 2>/dev/null)"

if [ ! -x "${locate}" ]; then

	echo "  Error, no 'locate' executable available." 1>&2

	exit 10

fi


if [ $ignore_case -eq 0 ]; then

	locate_case_opt="--ignore-case"

else

	locate_case_opt=""

fi


excluded_pattern="myriad-backups"

if [ -n "${TRASH}" ]; then

	excluded_pattern="${excluded_pattern}\|${TRASH}"

fi


if [ -z "${PAGER_NAME}" ]; then

	# Our shell defaults imply 'less', with relevant options:
	PAGER_NAME="/usr/bin/more"

fi

#"${locate}" "$1" | grep -v "${excluded_pattern}" | /bin/ls -l --color | ${PAGER_NAME} ${PAGER_PRESERVE_COLORS}

#(for e in $(locate --existing "$1" | grep -v "${excluded_pattern}"); do /bin/ls -1 -s --human-readable --color "$e" 2>&1; done) | ${PAGER_NAME} ${PAGER_PRESERVE_COLORS}

# Prompt included in pager; '--null' for proper xargs interpretation; not using
# directly locate --null as we want to use (line-based) grep beforehand, so
# newlines are transformed in null characters afterwards (thanks to "tr '\n'
# '\0"); '2>/dev/null' useful if the pager interrupts ls):
#
if [ $select_only_rst -eq 0 ]; then

	(echo "  Trying to locate '$1' (excluding the '${excluded_pattern}' pattern, selecting only RST files, and listing newly-modified files first):"; "${locate}" --existing ${locate_case_opt} "$1" | grep '\.rst$' | grep -v ${excluded_pattern} | tr '\n' '\0' | xargs --null /bin/ls --directory --sort=time -1 -s --human-readable --color 2>/dev/null) | "${PAGER_NAME}" ${PAGER_PRESERVE_COLORS}

else

	(echo "  Trying to locate '$1' (excluding the '${excluded_pattern}' pattern, and listing newly-modified files first):"; "${locate}" --existing ${locate_case_opt} "$1" | grep -v ${excluded_pattern} | tr '\n' '\0' | xargs --null /bin/ls --directory --sort=time -1 -s --human-readable --color 2>/dev/null) | "${PAGER_NAME}" ${PAGER_PRESERVE_COLORS}

fi
