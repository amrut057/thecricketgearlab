#!/usr/bin/env node
// md_to_html.js — converts a markdown draft to WordPress-ready HTML
// Usage: node scripts/md_to_html.js content/drafts/my-article.md

// Requires: npm install marked
const { marked } = require("marked");
const fs = require("fs");
const path = require("path");

const inputFile = process.argv[2];
if (!inputFile) {
  console.error("Usage: node md_to_html.js <input.md>");
  process.exit(1);
}

// Read the markdown file
let content = fs.readFileSync(inputFile, "utf8");

// Strip YAML frontmatter (--- ... ---)
content = content.replace(/^---[\s\S]*?---\n/, "");

// Configure marked for clean WordPress HTML
marked.setOptions({
  gfm: true,        // GitHub Flavoured Markdown (tables, etc.)
  breaks: false,
});

const html = marked.parse(content);

// Output to a temp file alongside the markdown
const outputFile = inputFile.replace(/\.md$/, ".html");
fs.writeFileSync(outputFile, html);

console.log(`HTML_CONVERTED: ${outputFile}`);
process.exit(0);
