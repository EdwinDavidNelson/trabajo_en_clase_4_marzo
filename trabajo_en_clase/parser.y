%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symbols.h"
int yylex();
void yyerror(const char *s);
extern FILE *yyin;

%}

/*Define the yylval structure*/
%union {
    int    i_val;
    double d_val;       /* nuevo: double */
    char   c_val;       /* nuevo: char */
    char*  s_val;       /* nuevo: string */
    int    type_enum;
    struct SymbolEntry *entry;
}

%token VAR
%token INT_TYPE DOUBLE_TYPE CHAR_TYPE BOOLEAN_TYPE STRING_TYPE
%token  COLON SEMICOLON LBRACKET RBRACKET ASSIGN

/*Type definitions for TOKEN*/
%token <entry>  IDENTIFIER
%token <i_val>  INT_LITERAL
%token <i_val>  BOOL_LITERAL
%token <d_val>  DOUBLE_LITERAL
%token <c_val>  CHAR_LITERAL
%token <s_val>  STRING_LITERAL

/*Defining types into the parser*/
%type <type_enum> data_type
%type <s_val>     expression

%%
program:
        program statement
        | /**/
        ;
statement:  variable_definition SEMICOLON;

data_type:
       INT_TYPE     { $$=TYPE_INT;     }
     | DOUBLE_TYPE  { $$=TYPE_DOUBLE;  }
     | CHAR_TYPE    { $$=TYPE_CHAR;    }
     | BOOLEAN_TYPE { $$=TYPE_BOOLEAN; }
     | STRING_TYPE  { $$=TYPE_STRING;  }
     ;

expression:
    INT_LITERAL     { char buf[64]; snprintf(buf,sizeof(buf),"%d",$1); $$=strdup(buf); }
  | DOUBLE_LITERAL  { char buf[64]; snprintf(buf,sizeof(buf),"%f",$1); $$=strdup(buf); }
  | CHAR_LITERAL    { char buf[4];  snprintf(buf,sizeof(buf),"%c",$1); $$=strdup(buf); }
  | BOOL_LITERAL    { $$= $1 ? strdup("1") : strdup("0"); }
  | STRING_LITERAL  { $$=$1; }
  ;

variable_definition: VAR COLON LBRACKET data_type RBRACKET IDENTIFIER ASSIGN expression {
    $6->data_type = (DataType) $4;
    printf("ASSIGN Value> ID:%s  TYPE: %i VALUE:%s\n", $6->identifier, $4, $8);
    switch($4){
        case TYPE_INT:     $6->i_value = atoi($8);   free($8); break;
        case TYPE_DOUBLE:  $6->d_value = atof($8);   free($8); break;
        case TYPE_CHAR:    $6->c_value = $8[0];      free($8); break;
        case TYPE_BOOLEAN: $6->i_value = atoi($8);   free($8); break;
        case TYPE_STRING:  $6->s_value = $8; /* heap: se libera con free_entry() */ break;
    }
}
;

%%

/* Error handler */
void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}

/*Main  Function*/
int main(int argc, char **argv) {
    if (argc > 1) {
        FILE *file = fopen(argv[1], "r");
        if (!file) {
            fprintf(stderr, "Could not open %s\n", argv[1]);
            return 1;
        }
        extern FILE *yyin;
        yyin = file;
    }

    int result = yyparse();

    if (result == 0) {
        printf("Parse Successful!\n");
    }

    return result;
}