
#define main log_compactor_main
#include "main.c"
#undef main

int passed = 0;
int failed = 0;

void check(int condition, const char *testName)
{
    if (condition)
    {
        printf("[PASS] %s\n", testName);
        passed++;
    }
    else
    {
        printf("[FAIL] %s\n", testName);
        failed++;
    }
}

int createTestFile(const char *path, const char *content)
{
    FILE *file = fopen(path, "w");

    if (file == NULL)
        return 0;

    fputs(content, file);
    return fclose(file) == 0;
}

/* Parser tests */

void testParser(void)
{
    char key[KEY_SIZE];
    char value[VALUE_SIZE];

    char valid[] = "name=Ahmed";
    check(parseRecord(valid, key, value) &&
          strcmp(key, "name") == 0 &&
          strcmp(value, "Ahmed") == 0,
          "Parse valid record");

    char missing[] = "nameAhmed";
    check(!parseRecord(missing, key, value),
          "Reject record without separator");

    char emptyKey[] = "=Ahmed";
    check(!parseRecord(emptyKey, key, value),
          "Reject empty key");

    char emptyValue[] = "name=";
    check(!parseRecord(emptyValue, key, value),
          "Reject empty value");

    char longKey[100];
    memset(longKey, 'a', 50);
    longKey[50] = '=';
    strcpy(longKey + 51, "value");

    check(!parseRecord(longKey, key, value),
          "Reject oversized key");

    char longValue[150];
    strcpy(longValue, "key=");
    memset(longValue + 4, 'b', 100);
    longValue[104] = '\0';

    check(!parseRecord(longValue, key, value),
          "Reject oversized value");
}

/* Compaction test: latest value and first appearance order */

void testDuplicateKeys(void)
{
    const char *input = "test_input.txt";

    createTestFile(input,
        "name=Ahmed\n"
        "age=20\n"
        "city=Cairo\n"
        "name=Mohamed\n"
        "age=25\n");

    Record *records = NULL;
    size_t count = 0;

    int result = compactLog(input, &records, &count);

    check(result &&
          count == 3 &&
          strcmp(records[0].key, "name") == 0 &&
          strcmp(records[0].value, "Mohamed") == 0 &&
          strcmp(records[1].key, "age") == 0 &&
          strcmp(records[1].value, "25") == 0 &&
          strcmp(records[2].key, "city") == 0 &&
          strcmp(records[2].value, "Cairo") == 0,
          "Keep latest values and preserve first appearance order");

    free(records);
    remove(input);
}

/* Malformed records must be skipped */

void testMalformedRecords(void)
{
    const char *input = "test_input.txt";

    createTestFile(input,
        "name=Ahmed\n"
        "invalid_record\n"
        "=emptykey\n"
        "emptyvalue=\n"
        "city=Cairo\n");

    Record *records = NULL;
    size_t count = 0;

    int result = compactLog(input, &records, &count);

    check(result &&
          count == 2 &&
          strcmp(records[0].key, "name") == 0 &&
          strcmp(records[1].key, "city") == 0,
          "Skip malformed records and continue processing");

    free(records);
    remove(input);
}

/* Long lines must be skipped safely */

void testLongLine(void)
{
    const char *input = "test_input.txt";
    FILE *file = fopen(input, "w");

    if (file == NULL)
    {
        check(0, "Skip long line and continue reading");
        return;
    }

    for (int i = 0; i < 300; i++)
        fputc('a', file);

    fputs("\nname=Ahmed\n", file);
    fclose(file);

    Record *records = NULL;
    size_t count = 0;

    int result = compactLog(input, &records, &count);

    check(result &&
          count == 1 &&
          strcmp(records[0].key, "name") == 0 &&
          strcmp(records[0].value, "Ahmed") == 0,
          "Skip long line and continue reading");

    free(records);
    remove(input);
}

/* Missing input file */

void testMissingFile(void)
{
    Record *records = NULL;
    size_t count = 0;

    remove("missing_test_file.txt");

    int result = compactLog(
        "missing_test_file.txt",
        &records,
        &count
    );

    check(!result && records == NULL && count == 0,
          "Handle missing input file");

    free(records);
}

/* Dynamic memory growth */

void testMemoryGrowth(void)
{
    const char *input = "test_input.txt";
    FILE *file = fopen(input, "w");

    if (file == NULL)
    {
        check(0, "Grow record array beyond initial capacity");
        return;
    }

    for (int i = 0; i < 12; i++)
        fprintf(file, "key%d=value%d\n", i, i);

    fputs("key0=updated\n", file);
    fclose(file);

    Record *records = NULL;
    size_t count = 0;

    int result = compactLog(input, &records, &count);

    check(result &&
          count == 12 &&
          strcmp(records[0].key, "key0") == 0 &&
          strcmp(records[0].value, "updated") == 0 &&
          strcmp(records[11].key, "key11") == 0,
          "Grow record array beyond initial capacity");

    free(records);
    remove(input);
}

/* Output file test */

void testWriteOutput(void)
{
    const char *output = "test_output.txt";

    Record records[2] = {
        {"name", "Ahmed"},
        {"city", "Cairo"}
    };

    int result = writeCompactedFile(output, records, 2);

    FILE *file = fopen(output, "r");
    char content[256] = "";

    if (file != NULL)
    {
        size_t length = fread(content, 1, sizeof(content) - 1, file);
        content[length] = '\0';
        fclose(file);
    }

    check(result &&
          strcmp(content, "name=Ahmed\ncity=Cairo\n") == 0,
          "Write compacted records to output file");

    remove(output);
}

int main(void)
{
    printf("Running Log Compactor Tests...\n\n");

    testParser();
    testDuplicateKeys();
    testMalformedRecords();
    testLongLine();
    testMissingFile();
    testMemoryGrowth();
    testWriteOutput();

    printf("\n-----------------------------\n");
    printf("Tests passed: %d\n", passed);
    printf("Tests failed: %d\n", failed);
    printf("-----------------------------\n");

    return failed == 0 ? 0 : 1;
}
