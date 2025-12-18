CC = gcc
CFLAGS = -Wall
LEX = flex
YACC = bison

all: robot

robot.tab.c robot.tab.h: robot.y
	$(YACC) -d robot.y

lex.yy.c: robot.l robot.tab.h
	$(LEX) robot.l

robot: lex.yy.c robot.tab.c
	$(CC) $(CFLAGS) -o robot lex.yy.c robot.tab.c -lm

clean:
	rm -f robot robot.tab.c robot.tab.h lex.yy.c

test: robot
	@echo "Testing with 'nn + ss':"
	@printf "nn + ss" | ./robot
	@echo -e "\n\nTesting with 'ne + so':"
	@printf "ne + so" | ./robot
	@echo -e "\n\nTesting with 'oosoooo + sesso':"
	@printf "oosoooo + sesso" | ./robot
	@echo ""

run: robot
	./robot