# Visual studio add-in for dynamics 365 finance and operations
Extensions to enhance the development experience, mostly with just the mouse.
These can only be done from the designer windows of the source objects

__Version support__: 10.0.10 and higher. If you want to install this for a system prior to 10.0.10, then see the __How to install__ section

## Choose Your Version

| Target Environment | Folder / Instructions |
| --- | --- |
| **Visual Studio 2026 (18.x) — UDE** | [How to install for Visual Studio 2026 (UDE)](#visual-studio-2026-ude-environments) · [`VS2026UDE/README.md`](VS2026UDE/README.md) (uses `AddinExtensions`, ships only `SSD365VSAddIn.dll`) |
| **Visual Studio 2022 / Cloud-Hosted Dev VMs** | [How to install for VS 2022 / Cloud-Hosted Dev VMs](#visual-studio-2022--cloud-hosted-dev-vms) |
| **Visual Studio 2019** | Select the `VS2019` branch and follow details from there |

__Support for VS2022 & VS2026 (UDE) added__
* [How to install the extension](#how-to-install-the-extension)
  * [Visual Studio 2026 (UDE Environments)](#visual-studio-2026-ude-environments)
  * [Visual Studio 2022 / Cloud-Hosted Dev VMs](#visual-studio-2022--cloud-hosted-dev-vms)
* [Features](#features)
  * [Settings based object creation](#settings-based-object-creation)
  * [Create Code extension](#create-code-extension)
  * [Create Extensions](#create-extensions)
  * [Create Labels](#create-labels)
  * [Create Inquire Security Duty from Privilege](#create-inquire-security-duty-from-privilege)
  * [Create Maintain Security Duty from Privilege](#create-maintain-security-duty-from-privilege)
  * [Create Maintain and Inquire Privilege from Menu item](#create-maintain-and-inquire-privilege-from-menu-item)
  * [Create Display menu item from a Form](#create-display-menu-item-from-a-form)
  * [Create Form from a Table](#create-form-from-a-table)
  * [Show the Label](#show-the-label)
  * [Create EDT from table field](#create-edt-from-table-field)
  * [Create from template](#create-from-template)
  
* [Experimental features](#experimental-features)
  * [Add missing references](#add-missing-references)
  * [Convert RunBaseBatch to SysOperation](#convert-runbasebatch-to-sysoperation)
  
# How to install the extension

## Visual Studio 2026 (UDE Environments)

> **Important UDE Note:** In UDE environments, `DynamicsDevConfig.xml` is **not** used for `AddInPaths`. Add-ins are loaded directly from the Dynamics 365 extension's `AddinExtensions` folder, and **only `SSD365VSAddIn.dll`** should be placed there (do **not** copy `Microsoft.VisualStudio.*`, `envdte*.dll`, `Microsoft.Dynamics.*`, or `Newtonsoft.Json.dll`, as extra SDK/interop DLLs cause MEF loading to fail).

**Option 1: Run from PowerShell script (Recommended — run as Administrator)**

Install from GitHub:
```Powershell
iex (iwr "https://raw.githubusercontent.com/shashisadasivan/SSD365VSAddIn/master/VS2026UDE/install.ps1" -UseBasicParsing).Content
```

Or install from a local clone of this repository:
```Powershell
.\VS2026UDE\install.ps1 -Local
```

To uninstall:
```Powershell
.\VS2026UDE\install.ps1 -Uninstall
```

**Option 2: Manual installation**
1. Download **only** [`VS2026UDE/OutputDlls/SSD365VSAddIn.dll`](VS2026UDE/OutputDlls/SSD365VSAddIn.dll).
2. Locate your Visual Studio 2026 Dynamics 365 extension folder containing `Microsoft.Dynamics.Framework.Tools.Extensibility.17.0.dll`:
   - `C:\Program Files\Microsoft Visual Studio\18\<Edition>\Common7\IDE\Extensions\<folder>\`
   - or `%LocalAppData%\Microsoft\VisualStudio\18*\Extensions\<folder>\` (for per-user installs)
3. Open (or create) the **`AddinExtensions`** subfolder inside that extension folder.
4. Copy **`SSD365VSAddIn.dll`** into `AddinExtensions` (Administrator privileges are required for `Program Files`).
5. Right-click `SSD365VSAddIn.dll` > **Properties** > check **Unblock** (if downloaded from the internet) and click **OK**.
6. Restart **Visual Studio 2026**.

**Where to find the menus & settings**
- **Main menu add-ins**: **`Extensions` > `Dynamics 365` > `Addins`**
- **Designer context menu add-ins**: Right-click elements inside **Table**, **Form**, **Class**, or **Security** designer windows (not Solution Explorer).
- **Model settings & templates**: When `AddinExtensions` is read-only (non-admin VS 2026), settings (`SSD365VSAddIn_<ModelName>.json`) and templates are stored under `%LocalAppData%\SSD365VSAddIn`.

For build instructions and troubleshooting, see [`VS2026UDE/README.md`](VS2026UDE/README.md).

## Visual Studio 2022 / Cloud-Hosted Dev VMs

**Option 1: Run from powershell script**
  ```Powershell
  iex (iwr "https://raw.githubusercontent.com/shashisadasivan/SSD365VSAddIn/master/Misc/install.ps1" -UseBasicParsing).Content
  ```
  
**Option 2: Mannual installation** (works for non admin users)
- Download all the dll files from the folder [OutputDlls](OutputDlls) 
  If you are installing on a version prior to 10.0.10, then grab the contents from the file PriorTo10.0.10.zip located in the folder
- Create a new folder e.g. c:\D365CustomAddIns
- Copy the dll files downloaded into the new folder created (Make sure to unblock the file from the properties)
- Close Visual studio & edit the file: C:\Users\<currentUser>\Documents\Visual Studio 2015\Settings\DynamicsDevConfig.xml
- Edit the following to the xml file
```xml
<?xml version="1.0" encoding="utf-8"?>
<DynamicsDevConfig xmlns:i="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://schemas.microsoft.com/dynamics/2012/03/development/configuration">
	<AddInPaths xmlns:d2p1="http://schemas.microsoft.com/2003/10/Serialization/Arrays">
		<d2p1:string>C:\D365CustomAddins</d2p1:string>
	</AddInPaths>
</DynamicsDevConfig>
```
**Note**: This AddIn works based off the settings of your model. Create / Open a project and select **Dynamics 365 > Addins > Model settings (SS D365)** this will create a settings file for this model required for the operation of most of the features


# Features

## Settings based object creation
Create settings per Model from the main menu Dynamics D365 > AddIns > Model Settings (SS D365)
The files are stored in the same folder where the DLL's are referenced by visual studio.
The labels to update are in the settings form, so that not all languages are updated. (possible bug when multiple file id are used)

## Create Code extension
Right click a Table, Class, Data entity, Form, Form data source to create a class extension for it

[Create class extension](https://github.com/shashisadasivan/SSD365VSAddIn/wiki/Create-Class-Extension)

## Create Extensions
Create extensions for Tables, Data entities, Forms, Base Enums and Security Duty

## Create Labels
Right click the element and choose Create label for properties (Fields, FieldGroups)
Currently this will add the label to the first label file (all languages) of the current model 

You can also create labels directly by opening the "Dynamics D365 > Addins > Create Labels (SS D365)"
This form will create a label and copy the Label Id to the clipboard.

[![Add labels to a Table](http://img.youtube.com/vi/Kv_dlCehPI4/0.jpg)](https://www.youtube.com/watch?v=Kv_dlCehPI4)

Labels updated for Table label, developer documentation, Field Labels, Field Help text, Field group
* Menu item
* Security Duty
* Security Privilege
* Security Role
* Forms - Partially done
* EDT
* Base enums

## Create labels in code
This will create labels in the methods for the following elements
* Class methods
* Data entity methods
* Table methods

## Create Inquire Security Duty from Privilege
Right privilege in designer mode and select **Create Inquire Security duty (SS D365)**

## Create Maintain Security Duty from Privilege
Right privilege in designer mode and select **Create Maintain Security duty (SS D365)**

## Create Maintain and Inquire Privilege from Menu item
Right privilege in designer mode and select **Create Maintain and view Privilege (SS D365)**

## Create Display menu item from a Form
Open the form, right click the Form name (left of designer) and select the AddIn **Create display menu item (SS D365)**

## Create Form from a Table
Open the table, Right click the Table name in the designer and select the AddIn **Create Form (SS D365)**

## Show the Label
Show the label of an element regardless if the label is defined on this element or its extended data type
Right click an element and select **Show the Label (SS D365)**
This will show the label and the help text of the element
Currenty works for 
  - Extended data types (shows the label and the help text)
  - Table field
  - Data entitiy field

## Create EDT from table field
Right click a field on the table and select **Create EDT (SS D365)**
This will create a EDT of that type, move the label & help label from the field to the EDT, apply the EDT name to the Field Extended data type property.

## Create from template
Tempaltes are a set of objects which are created with this Addin. Templates are defined using the XML files stored in the Metadata folder in the model. This add in utilizes the same XML files that you may want to use as templates allowing you to replace keywords.
The these files are stored in the Folder Templates (under AxClass). A text file dictates what keywords need to be replaced in the file.
This makes it customizable & you can add your own tempaltes over in the folder
The Add in is available under *Dynamics 365 > Add Ins > Create from template*
See [Issue #31](https://github.com/shashisadasivan/SSD365VSAddIn/issues/31) on this progress
Currently this only suppots AxClass & AxMenuItemAction objects in the template


# Experimental features

## Add missing references
When you get an error in your project similar to: *The name 'ABCPercentA' does not denote a class, a table, or an extended data type*, then you can add the missing references with this addin.
*Dynamics D365 > Add Ins > Add missing references - experimental (SS D365)*
See [Issue #24](https://github.com/shashisadasivan/SSD365VSAddIn/issues/24) on this progress

## Convert RunBaseBatch to SysOperation
This is an experimental feature
Converts a existing class which implements a RunBaseBatch to SysOperation.
Currently creates a contract class for the given RunBaseBatch class based on the dialog method

