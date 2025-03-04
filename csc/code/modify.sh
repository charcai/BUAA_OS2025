#!/bin/bash
CHAR=$2
INT=$3
sed -i '' "s/$CHAR/$INT/g" $1