# SSD365VSAddIn for Visual Studio 2026 (UDE)

This folder contains the standalone **Visual Studio 2026 (18.x)** build of **SSD365VSAddIn** targeting **Unified Developer Experience (UDE)** environments for Dynamics 365 Finance and Operations.

It is kept completely separate from the root `SSD365VSAddIn/` project so you can choose which Visual Studio version to install.

## Prerequisites

- **Visual Studio 2026** (version `18.x` — Community, Professional, Enterprise, or Preview)
- **Finance and Operations (Dynamics 365)** extension installed in Visual Studio 2026 (for UDE)
- **.NET Framework 4.8** targeting pack (when building from source)

> **Important UDE Note:** In Visual Studio 2026 UDE environments, `DynamicsDevConfig.xml` is **not** used to discover custom add-in folders (`AddInPaths` is backed by Visual Studio's internal settings store and the Tools > Options UI list is hidden). Instead, Visual Studio always loads add-ins from the extension's `AddinExtensions` subfolder.

---

## Option 1: Install via PowerShell Script (Recommended)

Open **PowerShell as Administrator** (required because `AddinExtensions` is normally located under `C:\Program Files\Microsoft Visual Studio\18\...`).

### Install from GitHub

```powershell
iex (iwr "https://raw.githubusercontent.com/shashisadasivan/SSD365VSAddIn/master/VS2026UDE/install.ps1" -UseBasicParsing).Content
```

### Install from Local Clone / Build

```powershell
.\VS2026UDE\install.ps1 -Local
```

You can preview what the script will do without modifying files by adding `-WhatIf`:

```powershell
.\VS2026UDE\install.ps1 -Local -WhatIf
```

### Uninstall

```powershell
.\VS2026UDE\install.ps1 -Uninstall
```

*(Optional)* If the Dynamics 365 extension is in a custom location, pass `-Vs2026ExtensionPath "<path-to-extension-folder>"`.

---

## Option 2: Manual Installation

1. Download **only** [`OutputDlls/SSD365VSAddIn.dll`](OutputDlls/SSD365VSAddIn.dll).
   > **WARNING:** Do **NOT** copy `Microsoft.VisualStudio.*`, `envdte*.dll`, `Microsoft.Dynamics.*`, or `Newtonsoft.Json.dll` into `AddinExtensions`. Visual Studio 2026 already loads those assemblies into `devenv.exe`. Placing extra Visual Studio SDK/interop DLLs in the add-in folder causes MEF's `DirectoryCatalog` to fail with `ReflectionTypeLoadException` and prevents **all** add-ins in that folder from loading.
2. Locate your Visual Studio 2026 Dynamics 365 extension folder:
   - Search under `C:\Program Files\Microsoft Visual Studio\18\<Edition>\Common7\IDE\Extensions\` for the subfolder containing `Microsoft.Dynamics.Framework.Tools.Extensibility.17.0.dll` (the subfolder name is randomized per install, e.g. `wi0q3k1z.5eu`).
   - Also check `%LocalAppData%\Microsoft\VisualStudio\18*\Extensions\` for per-user installs.
3. Open (or create) the **`AddinExtensions`** subfolder inside that extension folder.
4. Copy **`SSD365VSAddIn.dll`** into `AddinExtensions` (requires Administrator permissions for `Program Files`).
5. Right-click `SSD365VSAddIn.dll` > **Properties** > check **Unblock** (if downloaded from the internet) and click **OK**.
6. Restart **Visual Studio 2026**.

---

## Where to Find the Menu Items in Visual Studio 2026

### Main Menu Add-ins (4)
Go to **`Extensions` > `Dynamics 365` > `Addins`**:
- **Model settings (SS D365)**
- **Create labels (SS D365)**
- **Create from template**
- **Add missing references - experimental (SS D365)**

### Designer Context Menu Add-ins (13)
These appear only when you **open an element designer window** and right-click nodes inside the designer (not in Solution Explorer):
- **Table Designer**: Create EDT from field, Create Form from table, Create extension, Show the label, Create labels
- **Class Designer**: Create code extension, Convert RunBaseBatch to SysOperation
- **Form Designer**: Create extension, Form pattern utilities
- **Security Privilege / Duty Designer**: Create Maintain / Inquire Duty from Privilege, Create Privileges from Menu Item

---

## Model Settings & Templates Locations

Because `AddinExtensions` typically resides under `C:\Program Files\...` (which is read-only when running Visual Studio 2026 without elevation):

- **Model settings** (`SSD365VSAddIn_<ModelName>.json`):
  - If `AddinExtensions` is writable (e.g. VS running as Administrator), settings are stored alongside `SSD365VSAddIn.dll`.
  - Otherwise, settings automatically fall back to:
    ```text
    %LocalAppData%\SSD365VSAddIn\SSD365VSAddIn_<ModelName>.json
    ```
  - If a settings file already exists in the read-only assembly folder, it is still read as a fallback.
- **Templates** (for *Create from template*):
  - First checked next to the DLL at `<AddinExtensions>\Templates`.
  - Otherwise checked at:
    ```text
    %LocalAppData%\SSD365VSAddIn\Templates
    ```

---

## Building from Source

Open [`SSD365VSAddIn.sln`](SSD365VSAddIn.sln) in **Visual Studio 2026** and build `Release | Any CPU`, or run MSBuild 18 from PowerShell:

```powershell
& "C:\Program Files\Microsoft Visual Studio\18\Community\MSBuild\Current\Bin\MSBuild.exe" "VS2026UDE\SSD365VSAddIn.sln" /t:Rebuild /p:Configuration=Release
```

The project automatically discovers:
- Your Visual Studio 2026 installation (`Enterprise`, `Professional`, `Community`, or `Preview`)
- The randomized Dynamics 365 F&O extension folder containing `Microsoft.Dynamics.Framework.Tools.Extensibility.17.0.dll`

No machine-specific paths or `K:\AosService` references are hardcoded. You can override discovery if needed with `/p:Vs2026InstallRoot=<path>` or `/p:DynamicsVSToolsHintPath=<path>`.

The build outputs **only `SSD365VSAddIn.dll`** to [`OutputDlls/`](OutputDlls/).
