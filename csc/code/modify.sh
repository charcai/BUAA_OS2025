#!/bin/bash
CHAR=$2
INT=$3
FILE=$1
sed -i "s/$CHAR/$INT/g" "$FILE"