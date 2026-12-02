import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const targetDir = path.resolve(__dirname, '../');

const replacements = {
  'text-white': 'text-foreground',
  'text-slate-200': 'text-foreground',
  'text-slate-300': 'text-secondary-foreground',
  'text-slate-400': 'text-muted-foreground',
  'text-slate-500': 'text-muted-foreground',
  'bg-white/5': 'bg-foreground/5',
  'bg-white/10': 'bg-foreground/10',
  'bg-white/20': 'bg-foreground/20',
  'bg-white/30': 'bg-foreground/30',
  'border-white/5': 'border-foreground/5',
  'border-white/10': 'border-foreground/10',
  'border-white/20': 'border-foreground/20',
  'border-white/30': 'border-foreground/30',
  'bg-black': 'bg-background',
  'bg-[#020205]': 'bg-background',
  'bg-[#05060A]': 'bg-background',
  'bg-[#050510]': 'bg-background',
  'border-[#050510]': 'border-background',
  'border-black': 'border-background',
};

function walkDir(dir, callback) {
  fs.readdirSync(dir).forEach(f => {
    const dirPath = path.join(dir, f);
    const isDirectory = fs.statSync(dirPath).isDirectory();
    if (isDirectory) {
      walkDir(dirPath, callback);
    } else {
      if (dirPath.endsWith('.tsx') || dirPath.endsWith('.ts')) {
        callback(dirPath);
      }
    }
  });
}

let modifiedFiles = 0;

walkDir(targetDir, (filePath) => {
  let content = fs.readFileSync(filePath, 'utf8');
  let newContent = content;

  for (const [search, replace] of Object.entries(replacements)) {
    // Replace whole words/class names to avoid partial matches
    // Using simple replaceAll for exact class matches
    const regex = new RegExp(`\\b${search.replace(/[-\/\\^$*+?.()|[\]{}]/g, '\\$&')}\\b`, 'g');
    newContent = newContent.replace(regex, replace);
  }

  // Also replace simple string matches for things that regex word boundary might miss due to slashes
  for (const [search, replace] of Object.entries(replacements)) {
      if (search.includes('/')) {
        newContent = newContent.split(search).join(replace);
      }
      if (search.includes('#')) {
          newContent = newContent.split(search).join(replace);
      }
  }

  if (content !== newContent) {
    fs.writeFileSync(filePath, newContent, 'utf8');
    modifiedFiles++;
    console.log(`Updated: ${path.relative(targetDir, filePath)}`);
  }
});

console.log(`\nMigration complete! Modified ${modifiedFiles} files.`);
