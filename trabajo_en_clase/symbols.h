#ifndef SYMBOLS_H
#define SYMBOLS_H

typedef enum {
    TYPE_INT,
    TYPE_DOUBLE,
    TYPE_CHAR,
    TYPE_BOOLEAN,
    TYPE_STRING
} DataType;

typedef struct SymbolEntry {
    DataType data_type;
    int      i_value;    // usado para int y boolean (0 o 1)
    double   d_value;    // usado para double
    char     c_value;    // usado para char
    char*    s_value;    // usado para string
    char*    identifier;
} SymbolEntry;

// Prototipos
SymbolEntry* create_entry(char *name);
void         free_entry(SymbolEntry *entry);

#endif // SYMBOLS_H#ifndef SYMBOLS_H
