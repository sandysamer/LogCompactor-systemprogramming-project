
# Log Compactor

A C-based log compaction tool that processes key-value log records and removes duplicate keys while preserving their latest values.

## Project Overview

Log Compactor reads an input log file containing records in `key=value` format.

When a key appears multiple times, the program keeps only its latest value.

The output preserves the order in which keys first appeared.

## Example

### Input (log.txt)

```text
name=Ahmed
age=20
name=Ali
city=Cairo
```

### Output (compacted.txt)

```text
name=Ali
age=20
city=Cairo
```

## Features

- Reads log records from a text file.
- Parses key-value pairs.
- Detects duplicate keys.
- Keeps the latest value for each key.
- Preserves the order of first appearance.
- Uses dynamic memory allocation with `realloc`.
- Handles malformed records.
- Skips records that exceed the supported line length.
- Handles file-opening and file-reading errors.
- Releases allocated memory using `free`.

## Technologies

- C Programming Language
- Standard C Library
- GCC Compiler
- Git and GitHub

## Project Structure

```text
LogCompactor/
├── main.c
├── log.txt
├── compacted.txt
├── .gitignore
└── README.md
```

## Requirements

- GCC compiler
- Windows, Linux, or another system supporting GCC

## How to Compile

Run the following command in the project directory:

```bash
gcc -std=c11 -Wall -Wextra -o main main.c
```

## How to Run

On Windows:

```powershell
.\main.exe
```

On Linux:

```bash
./main
```

The program reads from `log.txt` and writes the compacted records to `compacted.txt`.

## Record Format

Each valid record must follow this format:

```text
key=value
```

Empty keys and empty values are considered invalid.

## Memory Management

The program uses dynamic memory allocation to store records.

The allocated capacity grows when additional records are needed.

All allocated memory is released before the program exits.

## Error Handling

The program handles:
- Input file opening errors.
- Input file reading errors.
- Output file creation errors.
- Output file writing errors.
- Memory allocation failures.
- Malformed records.
- Overly long records.

## Author

Developed as a System Programming project.
