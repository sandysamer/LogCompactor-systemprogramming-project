
#include <stdio.h>
#include <string.h>

#define main log_compactor_main
#include "main.c"
#undef main

int runTest(const char *testName, int result)
{
    if (result)
    {
        printf("PASS: %s\n", testName);
        return 1;
    }

    printf("FAIL: %s\n", testName);
    return 0;
}

int main(void)
{
    int passed = 0;
    int total = 6;

    char key[KEY_SIZE];
    char value[VALUE_SIZE];

    char validLine[] = "name=Ahmed";
    passed += runTest(
        "Valid record",
        parseRecord(validLine, key, value) == 1 &&
        strcmp(key, "name") == 0 &&
        strcmp(value, "Ahmed") == 0
    );

    char missingSeparator[] = "nameAhmed";
    passed += runTest(
        "Missing separator",
        parseRecord(missingSeparator, key, value) == 0
    );

    char emptyKey[] = "=Ahmed";
    passed += runTest(
        "Empty key",
        parseRecord(emptyKey, key, value) == 0
    );

    char emptyValue[] = "name=";
    passed += runTest(
        "Empty value",
        parseRecord(emptyValue, key, value) == 0
    );

    char longKey[KEY_SIZE + 20];
    memset(longKey, 'A', KEY_SIZE + 10);
    longKey[KEY_SIZE + 10] = '=';
    longKey[KEY_SIZE + 11] = '1';
    longKey[KEY_SIZE + 12] = '\0';

    passed += runTest(
        "Key too long",
        parseRecord(longKey, key, value) == 0
    );

    char longValue[VALUE_SIZE + 20];
    strcpy(longValue, "name=");
    memset(longValue + 5, 'A', VALUE_SIZE);
    longValue[VALUE_SIZE + 5] = '\0';

    passed += runTest(
        "Value too long",
        parseRecord(longValue, key, value) == 0
    );

    printf("\nTests passed: %d/%d\n", passed, total);

    return passed == total ? 0 : 1;
}
