.ONESHELL:

all: check.o src/main.c src/output.c
	gcc -Isrc/include src/main.c src/output.c -o out/main

check: check.c
	gcc -Isrc/include -c check.c -o check.o

run: out/main
	./out/main

clean:
	rm check.o out/main
