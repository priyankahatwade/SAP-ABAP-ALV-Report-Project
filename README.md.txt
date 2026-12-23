# SAP ABAP – Sales Order Management and ALV Reporting

## Project Overview

This project demonstrates Sales Order Management and Reporting using SAP ABAP and four Classical ALV (ABAP List Viewer) techniques.

The report retrieves sales order header and item information, along with customer and material details, and presents the data through different ALV display formats.

The objective is to demonstrate practical knowledge of SAP ABAP reporting, Open SQL, data retrieval, ALV configuration and event handling.

## Technologies Used

- SAP ABAP
- SAP GUI
- Open SQL
- Classical ALV
- SAP ECC / S/4HANA ABAP concepts

## SAP Database Tables Used

| Table | Description |
|---|---|
| VBAK | Sales Order Header Data |
| VBAP | Sales Order Item Data |
| KNA1 | Customer Master Data |
| MAKT | Material Description |

## ALV Techniques Implemented

The project demonstrates the following four Classical ALV techniques:

### 1. Classical ALV List
Function Module: `REUSE_ALV_LIST_DISPLAY`

Displays sales order information in a classical list format.

### 2. Classical ALV Grid
Function Module: `REUSE_ALV_GRID_DISPLAY`

Displays sales order information in an interactive grid format with standard ALV toolbar functionality.

### 3. Hierarchical Sequential ALV
Function Module: `REUSE_ALV_HIERSEQ_LIST_DISPLAY`

Displays sales order header and corresponding item information in a hierarchical parent-child relationship.

### 4. Block ALV
Function Modules:
- `REUSE_ALV_BLOCK_LIST_INIT`
- `REUSE_ALV_BLOCK_LIST_APPEND`
- `REUSE_ALV_BLOCK_LIST_DISPLAY`

Displays multiple related datasets as separate ALV blocks within one report.

## Key Features

- Sales order selection and filtering.
- Retrieval of sales order header and item details.
- Customer information retrieval from KNA1.
- Material descriptions retrieved from MAKT.
- Multiple Classical ALV display options.
- Dynamic ALV field catalog configuration.
- Zebra layout and column width optimization.
- Sorting and subtotal calculations.
- Quantity and currency-aware amount display.
- Total net value calculation by currency.
- Sales order drill-down navigation to VA03.
- ALV event handling and user commands.

## Selection Screen and Program Configuration

The report provides a selection screen to filter sales order data and choose the required ALV display technique.

### Selection Screen Components
- Parameters and Select-Options for data selection.
- Radio buttons for selecting the ALV display format.
- Selection texts for meaningful field labels.

### Text Elements
- Text Symbols for report headings and messages.
- Text Elements for maintaining reusable program texts.
- Selection Texts for displaying user-friendly labels on the selection screen.

## Key Technical Components

| ABAP Concept | Purpose |
|---|---|
| Open SQL | Retrieving data from SAP database tables |
| Internal Tables | Storing and processing retrieved data |
| Work Areas | Processing individual records |
| FOR ALL ENTRIES | Retrieving related records |
| Field Catalog | Defining ALV column properties |
| ALV Layout | Configuring ALV display settings |
| Sort Table | Defining sorting and subtotal options |
| ALV Events | Handling ALV events such as TOP-OF-PAGE |
| USER_COMMAND | Handling user interactions |
| SET PARAMETER ID | Passing sales order number to VA03 |
| CALL TRANSACTION | Navigating to the sales order display transaction |

## Project Structure

```text
SAP-ABAP-ALV-Reporting-Project/
│
├── README.md
│
├── src/
│   └── ZALV_PROJECT2.abap
│
└── screenshots/
    ├── list-alv.png
    ├── grid-alv.png
    ├── hierarchical-alv.png
    └── block-alv.png
```

## How to Execute the Project

1. Open SAP GUI and log in to your SAP system.
2. Navigate to transaction SE38.
3. Create an executable ABAP report named `ZALV_PROJECT2`.
4. Copy the source code from the `src` folder.
5. Paste the code into the ABAP Editor.
6. Activate the program.
7. Execute the report.
8. Enter the required selection criteria.
9. Choose the required ALV display technique using the radio buttons.
10. Execute and view the report output.

## Project Screenshots

Screenshots of the different ALV display techniques are available in the `screenshots` folder.

- Classical ALV List
- Classical ALV Grid
- Hierarchical Sequential ALV
- Block ALV

## Learning Outcomes

Through this project, I gained practical experience in:

- Developing executable ABAP reports.
- Working with standard SAP database tables.
- Retrieving and processing related business data.
- Implementing different Classical ALV techniques.
- Configuring field catalogs, layouts and sorting.
- Handling ALV events and user interactions.
- Navigating between SAP transactions using ABAP.

## Author

**Priyanka Hatwade**

SAP ABAP | S/4HANA Learning | ABAP Reporting