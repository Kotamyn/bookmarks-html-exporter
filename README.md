# 🌐 Bookmarks HTML Exporter

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue?logo=powershell)](https://docs.microsoft.com/powershell/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/Platform-Windows-lightgrey)](https://www.microsoft.com/windows)

A PowerShell script that converts Microsoft Edge bookmarks (stored in JSON format) into a standard **Netscape Bookmark HTML file** with embedded favicons. The generated file is ready for import into any browser (Chrome, Firefox, Yandex, Opera, Brave, etc.) and places bookmarks directly into the Bookmarks Bar.

## ✨ Features

- 🔍 **Auto-detection**: Automatically finds Edge bookmark files across all profiles (`Default`, `Profile 1`, `Profile 2`, etc.).
- 🖼️ **Real Favicons**: Downloads site icons and embeds them as `data:image;base64` directly into the HTML.
- 📌 **Bookmarks Bar Placement**: Uses the `PERSONAL_TOOLBAR_FOLDER` attribute so bookmarks land in the Bookmarks Bar, not in a separate folder.
- 🧹 **Deduplication**: Automatically removes duplicate URLs.
- 🌐 **Unicode Support**: Correctly decodes `\uXXXX` escape sequences in bookmark titles.
- ⚡ **Domain Caching**: Downloads each favicon only once, even if multiple bookmarks share the same domain.
- 🔒 **Clean Encoding**: Produces UTF-8 (no BOM) HTML files compatible with all browsers.
- 📊 **Progress Indicator**: Shows download progress for large bookmark collections.

## 🚀 Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/Kotamyn/bookmarks-html-exporter.git
cd bookmarks-html-exporter
```

### 2. Run the script

```powershell
powershell -ExecutionPolicy Bypass -File .\ConvertBookmarks.ps1
```

The script will automatically:
1. Find your Edge bookmarks file.
2. Extract all bookmarks and remove duplicates.
3. Download favicons for each domain.
4. Save `Edge_Bookmarks.html` to your Desktop.
5. Open the containing folder in Explorer.

## 📖 Usage

### Basic usage (auto-detect Edge profile)
```powershell
powershell -ExecutionPolicy Bypass -File .\ConvertBookmarks.ps1
```

### Specify custom input and output paths
```powershell
powershell -ExecutionPolicy Bypass -File .\ConvertBookmarks.ps1 -InputPath "C:\Path\To\Bookmarks" -OutputPath "C:\Path\To\Output.html"
```

### Fast mode (skip favicon download)
Useful for large collections (1000+ bookmarks) or offline environments. Edge will fetch icons automatically when you visit the sites.
```powershell
powershell -ExecutionPolicy Bypass -File .\ConvertBookmarks.ps1 -SkipIcons
```

### Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `-InputPath` | `string` | Edge's default `Bookmarks` file | Path to the Edge `Bookmarks` JSON file. |
| `-OutputPath` | `string` | `Desktop\Edge_Bookmarks.html` | Path where the HTML file will be saved. |
| `-SkipIcons` | `switch` | `false` | Skip downloading favicons for faster execution. |

## 📥 How to Import into Your Browser

### Microsoft Edge / Google Chrome / Brave / Yandex / Opera
1. Open your browser's **Bookmarks Manager** (`Ctrl + Shift + O`).
2. Click the **⋮ (three dots)** menu → **Import bookmarks**.
3. Choose **HTML file** and select the generated `Edge_Bookmarks.html`.
4. Your bookmarks will appear in the **Bookmarks Bar** with real favicons.

### Mozilla Firefox
1. Open **Library** (`Ctrl + Shift + O`).
2. Click **Import and Backup** → **Import Bookmarks from HTML**.
3. Select the generated file.

## 🛠️ Troubleshooting

### "Execution of scripts is disabled"
Run this command once in PowerShell to allow local scripts:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
```

### "File not found"
Make sure Edge has been launched at least once. The script looks for the bookmarks file at:
`%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Bookmarks`
If you use a custom profile, pass the path explicitly with `-InputPath`.

### Icons still show as globes after import
Some browsers ignore embedded Base64 favicons on import. In that case:
- Re-import with `-SkipIcons` — the browser will fetch icons when you visit each site.
- Or use the browser's built-in "Edit bookmark" feature to refresh individual icons.

## 📁 Project Structure

```text
edge-bookmarks-html-exporter/
├── convert.ps1          # Main PowerShell script
├── README.txt           # This file
└── LICENSE              # MIT License
```

## 🤝 Contributing

Contributions are welcome! Feel free to:
- Report bugs via [Issues](https://github.com/Kotamyn/edge-bookmarks-html-exporter/issues)
- Submit pull requests with improvements
- Suggest new features

## 📄 License

This project is licensed under the [MIT License](LICENSE).

## 🙏 Acknowledgments

- Bookmark HTML format follows the [Netscape Bookmark File Format](https://developer.mozilla.org/en-US/docs/Web/HTTP/Basics_of_HTTP/MIME_types#text_html).
- Favicon fetching uses [Google Favicon API](https://www.google.com/s2/favicons) and [DuckDuckGo Icons](https://icons.duckduckgo.com/).
