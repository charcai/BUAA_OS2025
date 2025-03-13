#!/bin/bash
if [ $# -eq 0 ]
then
	cat stderr.txt
fi
if [ $# -eq 1 ]
then
	sed -n "$1,\$p" stderr.txt
fi
if [ $# -eq 2 ]
then
	b=$2
	b=$[$b-1]
	sed -n "$1,$b p" stderr.txt
fi
