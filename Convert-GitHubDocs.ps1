<#
.SYNOPSIS
Converts a directory of alphabetically sorted Markdown files into a single, high-quality PDF using Pandoc and Typst.

.DESCRIPTION
This script is designed to consolidate multi-file Markdown documentation into one cohesive, well-structured PDF.
It uses a robust toolchain (Pandoc and Typst) to ensure high-quality output, proper Tables of Contents (TOC),
and reliable page numbering, solving common issues with HTML-to-PDF converters.

.PARAMETER SourceDirectory
The root directory containing the PowerShell Markdown documentation files.

.PARAMETER OutputFileName
The name of the resulting PDF file (e.g., 'PowershellCommands.pdf').

.PARAMETER DocumentTitle
The title to be used on the YAML title page and in the PDF metadata.

.EXAMPLE
# Convert the Commands documentation
Convert-GitHubDocsToPDF -SourceDirectory 'C:\Source\PowershellCommands' `
    -OutputFileName 'PowershellCommands.pdf' `
    -DocumentTitle 'Consolidated PowerShell Commands Documentation'

.EXAMPLE
# Convert the Concepts documentation
Convert-GitHubDocsToPDF -SourceDirectory 'C:\Source\PowershellConcepts' `
    -OutputFileName 'PowershellConcepts.pdf' `
    -DocumentTitle 'Consolidated PowerShell Concepts Documentation'
#>
function Convert-GitHubDocsToPDF {
    param(
        [Parameter(Mandatory=$true)]
        [string]$SourceDirectory,

        [Parameter(Mandatory=$true)]
        [string]$OutputFileName,

        [Parameter(Mandatory=$true)]
        [string]$DocumentTitle
    )

    # --- 1. Environment and Path Validation ---
    if (-not (Get-Command pandoc -ErrorAction SilentlyContinue)) {
        Write-Error "Pandoc is required but not found. Please ensure it is installed and in your PATH."
        return
    }

    if (-not (Get-Command typst -ErrorAction SilentlyContinue)) {
        Write-Error "Typst is required for the PDF engine but not found. Please ensure it is installed and in your PATH."
        return
    }

    # --- 2. Define YAML Metadata ---
    # The YAML block defines the title page, TOC, and author.
    # Pandoc/Typst will handle the dynamic \today and TOC generation.
    $yamlFrontMatter = @"
---
title: $DocumentTitle
author: Microsoft and Rusty Haley
date: \today
toc: true
toc-depth: 3
---
"@

    # --- 3. Gather and Concatenate Markdown Files ---
    Write-Host "Searching for Markdown files in: $SourceDirectory"

    $markdownFiles = Get-ChildItem -Path $SourceDirectory -Filter "*.md" -Recurse |
                     Sort-Object Name

    if (-not $markdownFiles) {
        Write-Warning "No Markdown files found. Exiting."
        return
    }

    Write-Host "Found $($markdownFiles.Count) files. Merging content..."

    # Start the content stream with the YAML header
    $mergedContent = @($yamlFrontMatter)

    # Append the content of each file, inserting a new page marker (which Pandoc respects)
    # The empty line and '---' ensures separation and forces Pandoc to treat each as a new document section.
    foreach ($file in $markdownFiles) {
        $mergedContent += "`r`n`r`n"
        $mergedContent += '---' # Pandoc-friendly separator
        $mergedContent += "`r`n`r`n"
        $mergedContent += Get-Content -Path $file.FullName -Raw
    }
    
    # --- 4. Pandoc/Typst Conversion ---
    Write-Host "Starting conversion to PDF using Pandoc and Typst engine..."
    
    $mergedContent | Out-String | pandoc `
        --from markdown+yaml_metadata_block `
        --output $OutputFileName `
        --pdf-engine typst `
        --standalone `
        --table-of-contents `
        --toc-depth 3 `
        --quiet
        # The default Typst template used by Pandoc will automatically suppress footers 
        # and generate the title page based on the YAML we supplied.

    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✅ Conversion Successful! Output file is: $($OutputFileName)" -ForegroundColor Green
        Write-Host "This PDF is ready for ingestion into NotebookLM." -ForegroundColor Green
    } else {
        Write-Error "Conversion failed. Pandoc/Typst returned an error (Exit Code: $LASTEXITCODE). Check your markdown syntax for errors."
    }
}

# Load the function into your session
# . .\Convert-GitHubDocs.ps1

# --- Example Usage ---

# 1. Convert PowerShell Commands documentation
# Convert-GitHubDocsToPDF -SourceDirectory 'C:\GitHub\PS_Docs\Commands' `
#     -OutputFileName 'PowershellCommands.pdf' `
#     -DocumentTitle 'Consolidated PowerShell Commands Documentation'

# 2. Convert PowerShell Concepts documentation
# Convert-GitHubDocsToPDF -SourceDirectory 'C:\GitHub\PS_Docs\Concepts' `
#     -OutputFileName 'PowershellConcepts.pdf' `
#     -DocumentTitle 'Consolidated PowerShell Concepts Documentation'