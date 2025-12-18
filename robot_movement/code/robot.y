%{
#include <stdio.h>
#include <math.h>
#include <stdlib.h>

int yylex(void);
void yyerror(const char* s);

/* Function declarations that use Position */
void calculate_distance(int x, int y, int* distance);
void compare_robots(int x1, int y1, int x2, int y2);
%}

%union {
    char ch;
    struct {
        int x;
        int y;
    } pos;
}

%token <ch> DIR
%token PLUS
%type <pos> D movement

%%

input: movement PLUS movement {
        compare_robots($1.x, $1.y, $3.x, $3.y);
    }
    ;

movement: D {
        $$ = $1;
    }
    ;

D: D D {
        $$.x = $1.x + $2.x;
        $$.y = $1.y + $2.y;
    }
    | DIR {
        $$.x = 0;
        $$.y = 0;
        switch($1) {
            case 'n': $$.y = 1; break;    /* north */
            case 's': $$.y = -1; break;   /* south */
            case 'e': $$.x = 1; break;    /* east */
            case 'o': $$.x = -1; break;   /* west (o for ouest) */
        }
    }
    ;

%%

void calculate_distance(int x, int y, int* distance) {
    *distance = abs(x) + abs(y);  /* Manhattan distance */
}

void compare_robots(int x1, int y1, int x2, int y2) {
    int dist1, dist2;
    calculate_distance(x1, y1, &dist1);
    calculate_distance(x2, y2, &dist2);
    
    printf("Robot 1 final position: (%d, %d)\n", x1, y1);
    printf("Robot 2 final position: (%d, %d)\n", x2, y2);
    printf("Robot 1 distance from origin: %d\n", dist1);
    printf("Robot 2 distance from origin: %d\n", dist2);
    
    if (dist1 > dist2) {
        printf("\nRobot 1 is farther from the origin!\n");
        printf("Distance: %d\n", dist1);
    } else if (dist2 > dist1) {
        printf("\nRobot 2 is farther from the origin!\n");
        printf("Distance: %d\n", dist2);
    } else {
        printf("\nBoth robots are at the same distance from the origin!\n");
        printf("Distance: %d\n", dist1);
    }
}

void yyerror(const char* s) {
    fprintf(stderr, "Error: %s\n", s);
}

int main() {
    printf("Enter robot movements in format: movement1 + movement2\n");
    printf("Directions: n (north), s (south), e (east), o (west/ouest)\n");
    printf("Example: nnes + sseeo\n> ");
    
    /* Parse until EOF */
    int result = yyparse();
    
    if (result == 0) {
        printf("Parsing completed successfully.\n");
    } else {
        printf("Parsing failed.\n");
    }
    
    return result;
}