CC = gcc
CFLAGS = -Wall
LEX = flex
YACC = bison

all: closet

closet.tab.c closet.tab.h: closet.y
	$(YACC) -d closet.y

lex.yy.c: closet.l closet.tab.h
	$(LEX) closet.l

closet: lex.yy.c closet.tab.c
	$(CC) $(CFLAGS) -o closet lex.yy.c closet.tab.c -lm

clean:
	rm -f closet closet.tab.c closet.tab.h lex.yy.c

test: closet
	@echo "=== Test 1: Valid configuration ==="
	@./closet test1.txt
	@echo ""
	@echo "=== Test 2: Boundary violation ==="
	@./closet test2.txt
	@echo ""
	@echo "=== Test 3: Overlapping boxes ==="
	@./closet test3.txt
	@echo ""

.PHONY: all clean test
