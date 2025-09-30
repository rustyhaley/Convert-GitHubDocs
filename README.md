PowerShell Documentation Converter for NotebookLM
Project Description
This project provides a robust PowerShell script utilizing the Pandoc and Typst toolchain to consolidate large, multi-file Markdown documentation sources (like those from the Microsoft PowerShell repository) into highly-structured, ingestion-optimized PDF and HTML files.

The primary goal is to produce two unified documents (Commands and Concepts) that maximize citation accuracy and retrieval quality when uploaded as sources into Google NotebookLM for personal study, Q&A, and flashcard generation.

🚀 Key Project Goals & Production Parameters
Parameter	Decision & Optimization	Rationale
I. Input Sources	Consolidate content from two distinct input directories: \reference\commands and \reference\concepts.	Creates two distinct source documents for better organization.
II. File Gathering	Find all *.md files recursively within the source directory and sort them alphabetically by filename before merging.	Ensures a predictable, repeatable order of content.
III. Merging Toolchain	Use PowerShell for file operations, Pandoc for conversion, and Typst as the PDF engine.	Solves the pain points of wkhtmltopdf (formatting) and ensures high-quality PDF typesetting.
IV. Dual Output Format	Generate both PDF and HTML files for each source (e.g., Commands.pdf and Commands.html).	Crucial for NotebookLM: HTML provides superior AI retrieval (RAG) accuracy, while PDF provides stable, human-friendly citations and page numbers.
V. Structure/TOC	A full Table of Contents (TOC) is required, going up to heading level 3 (toc-depth: 3).	Provided automatically via Pandoc and Typst.
VI. Metadata	YAML front matter will be injected for the title page with dynamic date (\today). Author: Microsoft and Rusty Haley.	Ensures professional title pages and metadata required for final documents.
VII. Footer Content	No footers or page numbers in the document body are required.	Simplifies the PDF template output.