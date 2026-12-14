# Log Compactor

A C-based log compaction tool with a graphical user interface that processes key-value log records and removes duplicate keys while preserving their original order.

## Project Overview

Log Compactor reads an input log file containing records in `key=value` format.

When a key appears multiple times, the program keeps only its latest value while preserving the order in which keys first appeared.

The project consists of a C core implementation and a PowerShell Windows Forms graphical interface.

## Example

**Input (`log.txt`)**
```text
name=Ahmed
age=20
name=Ali
city=Cairo
```

**Output (`compacted.txt`)**
```text
name=Ali
age=20
city=Cairo
```

## Features

- Reads and parses key-value records.
- Detects duplicate keys and updates their values.
- Preserves the order of first appearance.
- Uses dynamic memory allocation with `realloc`.
- Handles malformed and oversized records.
- Handles file and memory allocation errors.
- Releases allocated memory using `free`.
- Provides a graphical interface for entering and compacting records.
- Validates user input before processing.

## Technologies

- C (C11)
- GCC Compiler
- PowerShell
- Windows Forms
- Git and GitHub

## Project Structure

```text
LogCompactor/
├── main.c
├── tests.c
├── gui.ps1
├── log.txt
├── compacted.txt
├── .gitignore
└── README.md
```

## Requirements

- GCC compiler
- Windows PowerShell
- Windows operating system for the graphical interface

## How to Compile

Open a terminal in the project directory and run:

```powershell
gcc -std=c11 -Wall -Wextra -o main.exe main.c
```

## How to Run the GUI

Run the following command:

```powershell
powershell -ExecutionPolicy Bypass -File .\gui.ps1
```

The graphical interface allows users to:
- Enter keys and values.
- Add records to the input list.
- Validate user input.
- Compact the records.
- View the final output.

## How to Run the C Program Directly

On Windows:

```powershell
.\main.exe
```

On Linux:

```bash
gcc -std=c11 -Wall -Wextra -o main main.c
./main
```

The program reads from `log.txt` and writes the compacted records to `compacted.txt`.

## Running Tests

Compile the test file:

```powershell
gcc -std=c11 -Wall -Wextra -o tests.exe tests.c
```

Run the tests:

```powershell
.\tests.exe
```

The test suite contains 12 tests covering record parsing, duplicate keys, malformed records, long lines, missing input files, dynamic memory growth, and output file writing.

## Record Format

Each valid record must follow this format:

```text
key=value
```

Empty keys and empty values are considered invalid.

## Memory Management

The program uses dynamic memory allocation to store records. The allocated capacity grows when additional records are needed.

All allocated memory is released before the program exits.

## Error Handling

The program handles:
- Input file opening errors.
- Input file reading errors.
- Output file creation and writing errors.
- Memory allocation failures.
- Malformed records.
- Oversized records.

## Author

Developed as a System Programming project.