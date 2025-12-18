%{
#include "closet.tab.h"
#include <stdlib.h>
#include <string.h>
%}

%%

"closet"        { return CLOSET; }
"box"           { return BOX; }
"width"         { return WIDTH; }
"height"        { return HEIGHT; }
"at"            { return AT; }
[a-zA-Z_][a-zA-Z0-9_]* { 
                    yylval.str = strdup(yytext); 
                    return IDENTIFIER; 
                }
[0-9]+          { yylval.num = atoi(yytext); return NUMBER; }
","             { return COMMA; }
"("             { return LPAREN; }
")"             { return RPAREN; }
"{"             { return LBRACE; }
"}"             { return RBRACE; }
";"             { return SEMICOLON; }
[ \t\n]+        { /* ignore whitespace */ }
"#"[^\n]*       { /* ignore comments */ }
"//"[^\n]*      { /* ignore C++ style comments */ }
.               { 
                    fprintf(stderr, "Unexpected character: %s\n", yytext); 
                }

%%

int yywrap() {
    return 1;
}
