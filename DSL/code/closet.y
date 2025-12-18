%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern FILE* yyin;
int yylex(void);
void yyerror(const char* s);

typedef struct Box {
    char* id;
    int x;
    int y;
    int width;
    int height;
    struct Box* next;
} Box;

typedef struct {
    int width;
    int height;
    Box* boxes;
} Closet;

Closet closet;
int error_count = 0;

void add_box(char* id, int x, int y, int width, int height);
void check_constraints();
int check_overlap(Box* b1, Box* b2);
int check_boundary(Box* box);
int check_duplicate_id(char* id);
void print_report();
void free_boxes();
%}

%union {
    int num;
    char* str;
}

%token CLOSET BOX WIDTH HEIGHT AT
%token LPAREN RPAREN LBRACE RBRACE SEMICOLON COMMA
%token <num> NUMBER
%token <str> IDENTIFIER

%type <num> dimension

%%

configuration: closet_def box_list {
        check_constraints();
        print_report();
        free_boxes();
    }
    ;

closet_def: CLOSET WIDTH NUMBER HEIGHT NUMBER LBRACE RBRACE {
        closet.width = $3;
        closet.height = $5;
        closet.boxes = NULL;
        printf("=== Closet Configuration Parser ===\n");
        printf("Closet dimensions: %d x %d\n\n", closet.width, closet.height);
    }
    | CLOSET WIDTH NUMBER HEIGHT NUMBER SEMICOLON {
        closet.width = $3;
        closet.height = $5;
        closet.boxes = NULL;
        printf("=== Closet Configuration Parser ===\n");
        printf("Closet dimensions: %d x %d\n\n", closet.width, closet.height);
    }
    ;

box_list: box_list box_def
    | box_def
    |
    ;

box_def: BOX IDENTIFIER AT LPAREN NUMBER COMMA NUMBER RPAREN WIDTH NUMBER HEIGHT NUMBER SEMICOLON {
        add_box($2, $5, $7, $10, $12);
    }
    ;

dimension: NUMBER { $$ = $1; }
    ;

%%

void add_box(char* id, int x, int y, int width, int height) {
    Box* new_box = (Box*)malloc(sizeof(Box));
    new_box->id = id;
    new_box->x = x;
    new_box->y = y;
    new_box->width = width;
    new_box->height = height;
    new_box->next = closet.boxes;
    closet.boxes = new_box;
}

int check_duplicate_id(char* id) {
    Box* current = closet.boxes;
    int count = 0;
    while (current != NULL) {
        if (strcmp(current->id, id) == 0) {
            count++;
        }
        current = current->next;
    }
    return count > 1;
}

int check_boundary(Box* box) {
    if (box->x < 0 || box->y < 0) {
        return 0;
    }
    if (box->x + box->width > closet.width) {
        return 0;
    }
    if (box->y + box->height > closet.height) {
        return 0;
    }
    return 1;
}

int check_overlap(Box* b1, Box* b2) {
    // Boxes don't overlap if one is to the left, right, above, or below the other
    if (b1->x >= b2->x + b2->width) return 0;  // b1 is to the right of b2
    if (b1->x + b1->width <= b2->x) return 0;  // b1 is to the left of b2
    if (b1->y >= b2->y + b2->height) return 0; // b1 is above b2
    if (b1->y + b1->height <= b2->y) return 0; // b1 is below b2
    return 1; // They overlap
}

void check_constraints() {
    Box* current = closet.boxes;
    
    printf("=== Constraint Validation ===\n\n");
    
    // Check for duplicate IDs
    current = closet.boxes;
    while (current != NULL) {
        if (check_duplicate_id(current->id)) {
            printf("ERROR: Duplicate box identifier '%s'\n", current->id);
            error_count++;
        }
        current = current->next;
    }
    
    // Check boundaries
    current = closet.boxes;
    while (current != NULL) {
        if (!check_boundary(current)) {
            printf("ERROR: Box '%s' at (%d,%d) with size %dx%d exceeds closet boundaries\n",
                   current->id, current->x, current->y, current->width, current->height);
            error_count++;
        }
        current = current->next;
    }
    
    // Check overlaps
    Box* b1 = closet.boxes;
    while (b1 != NULL) {
        Box* b2 = b1->next;
        while (b2 != NULL) {
            if (check_overlap(b1, b2)) {
                printf("ERROR: Box '%s' at (%d,%d) overlaps with box '%s' at (%d,%d)\n",
                       b1->id, b1->x, b1->y, b2->id, b2->x, b2->y);
                error_count++;
            }
            b2 = b2->next;
        }
        b1 = b1->next;
    }
    
    if (error_count == 0) {
        printf("✓ All constraints satisfied!\n");
    } else {
        printf("\n⚠ Total errors found: %d\n", error_count);
    }
    printf("\n");
}

void print_report() {
    printf("=== Configuration Report ===\n\n");
    printf("Closet: %d x %d\n\n", closet.width, closet.height);
    
    if (closet.boxes == NULL) {
        printf("No boxes defined.\n");
        return;
    }
    
    printf("Boxes:\n");
    printf("%-15s %-10s %-10s %-10s %-10s\n", "ID", "Position", "Width", "Height", "Status");
    printf("---------------------------------------------------------------\n");
    
    Box* current = closet.boxes;
    while (current != NULL) {
        char pos[20];
        sprintf(pos, "(%d,%d)", current->x, current->y);
        
        int valid = check_boundary(current);
        Box* other = closet.boxes;
        while (other != NULL && valid) {
            if (other != current && check_overlap(current, other)) {
                valid = 0;
            }
            other = other->next;
        }
        
        printf("%-15s %-10s %-10d %-10d %s\n", 
               current->id, pos, current->width, current->height,
               valid ? "OK" : "ERROR");
        current = current->next;
    }
    
    printf("\n");
    if (error_count == 0) {
        printf("Configuration is valid ✓\n");
    } else {
        printf("Configuration has %d error(s) ✗\n", error_count);
    }
}

void free_boxes() {
    Box* current = closet.boxes;
    while (current != NULL) {
        Box* next = current->next;
        free(current->id);
        free(current);
        current = next;
    }
}

void yyerror(const char* s) {
    fprintf(stderr, "Parse error: %s\n", s);
}

int main(int argc, char** argv) {
    if (argc > 1) {
        FILE* fp = fopen(argv[1], "r");
        if (!fp) {
            fprintf(stderr, "Cannot open file: %s\n", argv[1]);
            return 1;
        }
        yyin = fp;
    }
    
    int result = yyparse();
    
    if (argc > 1) {
        fclose(yyin);
    }
    
    return (result == 0 && error_count == 0) ? 0 : 1;
}
