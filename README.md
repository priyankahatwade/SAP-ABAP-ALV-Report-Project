# SAP ABAP – Sales Order Management and ALV Reporting

## Project Overview

This project demonstrates Sales Order Management and Reporting using SAP ABAP and four Classical ALV display techniques.

## Technologies Used
- SAP ABAP
- SAP GUI
- SAP ECC / S/4HANA-compatible ABAP concepts
- Classical ALV Function Modules

## SAP Tables Used
| Table | Description |
|---|---|
| VBAK | Sales Order Header |
| VBAP | Sales Order Item |
| KNA1 | Customer Master |
| MAKT | Material Description |

## ALV Techniques Implemented
1. Classical ALV List – REUSE_ALV_LIST_DISPLAY
2. Classical ALV Grid – REUSE_ALV_GRID_DISPLAY
3. Hierarchical Sequential ALV – REUSE_ALV_HIERSEQ_LIST_DISPLAY
4. Block ALV – REUSE_ALV_BLOCK_LIST

## Key Features
- Sales order selection and filtering
- Customer and material information retrieval
- Field catalog and ALV layout configuration
- Sorting and subtotal calculations
- Currency-aware amount totals
- Sales order navigation to VA03
- Multiple ALV display options

## Project Structure
- `src/` – ABAP source code
- `screenshots/` – Project output screenshots

## How to Execute
1. Open SAP GUI.
2. Navigate to SE38.
3. Create report `ZALV_PROJECT2`.
4. Copy the source code into the ABAP Editor.
5. Activate the program.
6. Execute and select an ALV display option.

## Author
Priyanka Hatwade

*This project is intended for learning and demonstrating SAP ABAP reporting concepts.*
