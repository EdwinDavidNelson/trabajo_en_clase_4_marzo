#include "symbols.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

SymbolEntry* root_table = NULL;

SymbolEntry* create_entry(char* name) {
    // Asignar en memoria el nodo
    SymbolEntry *node = (SymbolEntry*) malloc(sizeof(SymbolEntry));

    node->data_type  = TYPE_INT;
    node->i_value    = 0;
    node->d_value    = 0.0;
    node->c_value    = '\0';
    node->s_value    = NULL;   // string empieza en NULL
    node->identifier = strdup(name);

    printf("Entry created: %s\n", name);

    return node;
}

/* Libera la memoria de una entrada.
   Para strings heap-allocated (malloc / strdup) se hace free().
   El identifier siempre fue creado con strdup, por lo que tambien se libera. */
void free_entry(SymbolEntry *entry) {
    if (!entry) return;

    // Liberar string solo si fue asignado en heap
    if (entry->data_type == TYPE_STRING && entry->s_value != NULL) {
        free(entry->s_value);
        entry->s_value = NULL;
    }

    // El identifier siempre se creo con strdup -> necesita free
    if (entry->identifier != NULL) {
        free(entry->identifier);
        entry->identifier = NULL;
    }

    free(entry);
}