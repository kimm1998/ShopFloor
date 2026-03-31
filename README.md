# ShopFloor — Business Central AL Extension

A Shop Floor Management extension for Microsoft Dynamics 365 Business Central. It provides shop floor employees with tools for tracking production orders, logging time, scanning barcodes, managing quality tests, and approving time sheets — all within Business Central.

---

## Project Structure

```
ShopFloor/
├── app.json                          # Extension manifest (ID, version, dependencies)
├── GeneratedPermission.permissionset.al  # Permission set for shop floor users
├── Layouts/
│   └── ShopFloorEmployeeQR.rdl       # RDLC report layout for employee QR codes
└── src/
    ├── codeunit/                     # Business logic codeunits (Cod501xx)
    ├── controladdin/
    │   └── TextboxControl/           # Barcode input control add-in (AL + JS/CSS)
    ├── Enum/                         # Enum definitions
    ├── page/                         # Pages (Pag501xx)
    ├── pageextension/                # Page extensions (Tab-Ext501xx)
    ├── reportextension/              # Report extensions (RepExt.al)
    ├── Reports/                      # Reports (Rep.501xx)
    ├── table/                        # Tables (Tab501xx)
    ├── tableextension/               # Table extensions
    └── Wizard/                       # Assisted setup wizards
```

Object IDs used: **50100 – 50199**

---

## Prerequisites

- [Visual Studio Code](https://code.visualstudio.com/)
- [AL Language extension](https://marketplace.visualstudio.com/items?itemName=ms-dynamics-smb.al) for VS Code
- Access to a Business Central sandbox or Docker container
- The following BC base app symbols in `.alpackages/`

---

## Build & Deploy

1. Open the repository folder in VS Code.
2. Create `.vscode/launch.json` from the template below (it is excluded from source control because it contains environment-specific credentials):
   ```json
   {
       "version": "0.2.0",
       "configurations": [
           {
               "type": "al",
               "request": "launch",
               "name": "Your BC Sandbox",
               "environmentType": "Sandbox",
               "environmentName": "sandbox",
               "tenant": "<your-tenant-id>"
           }
       ]
   }
   ```
3. Run **AL: Download Symbols** (`Ctrl+Shift+P`) to download dependency symbols into `.alpackages/`.
4. Press **F5** to build and publish the extension to your sandbox, or run **AL: Package** to produce a `.app` file.

---

## Key Features

| Area | Objects |
|---|---|
| Shop Floor Activities | `Pag50138` |
| Employee Ledgers | `Pag50112` |
| Supervisor Dashboard | `Pag50150` |
| Approval Time Sheets | `Pag50147` |
| Quality Test Management | `Cod50102`, `Cod50105` |
| Barcode Scanning (Control Add-in) | `src/controladdin/TextboxControl/` |
| Employee QR Code Report | `Rep.50100` |

---

## Contributing

- Object IDs must stay within the **50100–50199** range.
- Follow the existing file naming convention: `<ObjectType><ID>.<DescriptiveName>.al` (e.g. `Cod50104.UserFilterManagement.al`).
- Do not commit `.vscode/launch.json` (it is in `.gitignore` because it may contain tenant secrets).
- Do not commit `.alpackages/` or `.vscode/.alcache/` (build artifacts).
