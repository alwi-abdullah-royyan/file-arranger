# 📁 File Categorizer Batch Script

A Windows batch script that organizes files into folders based on custom formats. It scans the current directory, matches file types based on `format.ini`, and moves them into specified folders. Unknown formats are prompted for action.

---

## 🧰 Features

- Checks for sufficient disk space before running
- Moves files based on patterns in `format.ini`
- Handles duplicate files (overwrite / delete / skip)
- Ignores specific formats listed in `whitelist.ini`
- Skips previously skipped files (`tmpskip.ini`)
- Prompts the user to create new categories for unknown formats

---

## 📂 File Descriptions

- **`file_arranger.bat`** – The main script
- **`format.ini`** – Format-to-folder mapping (e.g., `*.pdf Documents`)
- **`whitelist.ini`** – File extensions that should not be moved or prompted
- **`tmpskip.ini`** – Temporarily holds files skipped during one run (auto-deleted at the end)

---

## 🖥️ Usage

1. Place `file_arranger.bat` in the folder with the files you want to sort.
2. Double-click the batch file **or** run it via Command Prompt:
   ```cmd
   file_arranger.bat
