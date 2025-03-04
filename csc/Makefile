all: code/fibo.c code/main.c
	cd code && make && cd ..;\
	gcc code/fibo.o code/main.o -o fibo

clean:
	rm -f code/*.o