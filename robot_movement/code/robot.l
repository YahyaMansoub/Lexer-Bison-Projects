%{
#include "robot.tab.h"
#include <stdlib.h>
%}

%%

[nN]     { yylval.ch = 'n'; return DIR; }
[sS]     { yylval.ch = 's'; return DIR; }
[eE]     { yylval.ch = 'e'; return DIR; }
[oO]     { yylval.ch = 'o'; return DIR; }
"+"      { return PLUS; }
[ \t]    { /* ignore spaces and tabs */ }
\n       { return 0; }  /* Return 0 on newline to end parsing */
.        { 
            fprintf(stderr, "Error: Invalid character '%c'\n", yytext[0]); 
            return 0; 
          }

%%

int yywrap() {
    return 1;
}