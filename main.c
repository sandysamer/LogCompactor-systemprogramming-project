
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define INITIAL_CAPACITY 10
#define KEY_SIZE 50
#define VALUE_SIZE 100
#define LINE_SIZE 256

typedef struct
{
    char key[KEY_SIZE];
    char value[VALUE_SIZE];

} Record;

enum ReadStatus
{
    READ_ERROR = -2,
    LINE_TOO_LONG = -1,
    END_OF_FILE = 0,
    LINE_OK = 1
};


// Function 1: Read one complete line safely
int readLogLine(FILE *file, char *line, size_t size)
{
    if (size < 2)
        return READ_ERROR;

    size_t length = 0;
    int ch;
    int tooLong = 0;
    int gotAny = 0;

    while ((ch = fgetc(file)) != EOF && ch != '\n')
    {
        gotAny = 1;

        if (length < size - 1)
        {
            line[length++] = (char)ch;
        }
        else
        {
            tooLong = 1;
        }
    }

    if (ch == EOF && ferror(file))
        return READ_ERROR;

    if (!gotAny && ch == EOF)
        return END_OF_FILE;

    if (length > 0 && line[length - 1] == '\r')
        length--;

    line[length] = '\0';

    if (tooLong)
        return LINE_TOO_LONG;

    return LINE_OK;
}


// Function 2: Parse a log record
int parseRecord(char *line, char *key, char *value)
{
    char *separator = strchr(line, '=');

    if (separator == NULL)
        return 0;

    *separator = '\0';

    char *parsedKey = line;
    char *parsedValue = separator + 1;

    if (strlen(parsedKey) == 0 ||
        strlen(parsedValue) == 0)
        return 0;

    if (strlen(parsedKey) >= KEY_SIZE ||
        strlen(parsedValue) >= VALUE_SIZE)
        return 0;

    strcpy(key, parsedKey);
    strcpy(value, parsedValue);

    return 1;
}


// Function 3: Find an existing key
size_t findRecord(Record records[],
                  size_t count,
                  const char *key)
{
    for (size_t i = 0; i < count; i++)
    {
        if (strcmp(records[i].key, key) == 0)
            return i;
    }

    return (size_t)-1;
}


// Function 4: Increase memory capacity
int growRecords(Record **records, size_t *capacity)
{
    size_t newCapacity;

    if (*capacity == 0)
    {
        newCapacity = INITIAL_CAPACITY;
    }
    else
    {
        if (*capacity > ((size_t)-1) / 2)
            return 0;

        newCapacity = (*capacity) * 2;
    }

    if (newCapacity > ((size_t)-1) / sizeof(Record))
        return 0;

    Record *temp = realloc(
        *records,
        newCapacity * sizeof(Record)
    );

    if (temp == NULL)
        return 0;

    *records = temp;
    *capacity = newCapacity;

    printf("Memory capacity increased to %zu records.\n",
           newCapacity);

    return 1;
}


// Function 5: Read and compact the log file
int compactLog(const char *inputPath,
               Record **records,
               size_t *recordCount)
{
    FILE *input;
    char line[LINE_SIZE];

    size_t count = 0;
    size_t capacity = 0;

    *records = NULL;
    *recordCount = 0;

    input = fopen(inputPath, "r");

    if (input == NULL)
    {
        printf("Error opening input file!\n");
        return 0;
    }

    int status;

    while ((status = readLogLine(input, line, sizeof(line)))
           != END_OF_FILE)
    {
        if (status == READ_ERROR)
        {
            printf("Error reading input file!\n");
            fclose(input);
            free(*records);
            *records = NULL;
            return 0;
        }

        if (status == LINE_TOO_LONG)
        {
            printf("Warning: Long record skipped.\n");
            continue;
        }

        char key[KEY_SIZE];
        char value[VALUE_SIZE];

        if (!parseRecord(line, key, value))
        {
            printf("Warning: Malformed record skipped.\n");
            continue;
        }

        size_t index = findRecord(*records, count, key);

        if (index != (size_t)-1)
        {
            strcpy((*records)[index].value, value);
        }
        else
        {
            if (count == capacity)
            {
                if (!growRecords(records, &capacity))
                {
                    printf("Memory allocation failed!\n");
                    fclose(input);
                    free(*records);
                    *records = NULL;
                    return 0;
                }
            }

            strcpy((*records)[count].key, key);
            strcpy((*records)[count].value, value);

            count++;
        }
    }

    if (fclose(input) != 0)
    {
        printf("Error closing input file!\n");
        free(*records);
        *records = NULL;
        return 0;
    }

    *recordCount = count;

    return 1;
}


// Function 6: Write compacted records
int writeCompactedFile(const char *outputPath,
                       Record records[],
                       size_t count)
{
    FILE *output = fopen(outputPath, "w");

    if (output == NULL)
    {
        printf("Error creating output file!\n");
        return 0;
    }

    for (size_t i = 0; i < count; i++)
    {
        if (fprintf(output, "%s=%s\n",
                    records[i].key,
                    records[i].value) < 0)
        {
            printf("Error writing output file!\n");
            fclose(output);
            return 0;
        }
    }

    if (fclose(output) != 0)
    {
        printf("Error closing output file!\n");
        return 0;
    }

    return 1;
}


// Main Function
int main()
{
    Record *records = NULL;
    size_t recordCount = 0;

    printf("Starting Log Compactor...\n\n");

    if (!compactLog("log.txt", &records, &recordCount))
    {
        printf("Compaction failed!\n");
        return 1;
    }

    if (!writeCompactedFile("compacted.txt",
                            records,
                            recordCount))
    {
        printf("Failed to save compacted file!\n");
        free(records);
        return 1;
    }

    printf("\nCompaction completed successfully!\n");
    printf("Total records: %zu\n", recordCount);
    printf("Output saved to compacted.txt\n");

    free(records);

    return 0;
}
