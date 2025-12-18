# Closet Configuration Parser

A domain-specific language (DSL) parser for validating box placements in a closet using Flex and Bison.

## Project Description

This project implements a syntactic and semantic analyzer that processes textual descriptions of box placements inside a closet. The system validates spatial and structural constraints including:

- Boundary violations (boxes exceeding closet dimensions)
- Overlapping boxes
- Duplicate identifiers

## Grammar

The DSL follows this BNF grammar:

```
configuration → closet_def box_list

closet_def → CLOSET WIDTH number HEIGHT number { }
           | CLOSET WIDTH number HEIGHT number ;

box_list → box_list box_def
         | box_def
         | ε

box_def → BOX identifier AT ( number , number ) WIDTH number HEIGHT number ;
```

## File Format

Example configuration file:

```
# Closet definition
closet width 100 height 100 {}

# Box definitions
box shelf1 at (10, 10) width 30 height 20;
box shelf2 at (50, 10) width 30 height 20;
box drawer at (10, 40) width 40 height 25;
```

## Building

```bash
make
```

## Usage

```bash
./closet <configuration_file>
```

## Testing

Run all test cases:
```bash
make test
```

Individual tests:
```bash
./closet test1.txt  # Valid configuration
./closet test2.txt  # Boundary violation
./closet test3.txt  # Overlapping boxes
./closet test4.txt  # Duplicate IDs
```

## Output

The parser generates a detailed report including:
- Closet dimensions
- List of all boxes with positions and dimensions
- Constraint validation results
- Error messages for violations

## Implementation Details

- **closet.l**: Flex lexical analyzer
- **closet.y**: Bison parser with semantic checks
- **Makefile**: Build automation

## Validation Rules

1. **Boundary Check**: Each box must fit entirely within closet boundaries
   - `0 ≤ x < closet_width`
   - `0 ≤ y < closet_height`
   - `x + box_width ≤ closet_width`
   - `y + box_height ≤ closet_height`

2. **Overlap Check**: No two boxes can occupy the same space
   - Uses rectangle intersection algorithm

3. **Unique Identifiers**: Each box must have a unique ID

## Author

Yahya Mansoub
UM6P - College of Computing
Compilers Course - 2025
