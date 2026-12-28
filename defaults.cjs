// Umbrel changes to Dashwise 0.5 defaults. No existing user data is touched.
const fs = require('node:fs');
const file = 'public/default-config.json';
const defaults = JSON.parse(fs.readFileSync(file, 'utf8'));
if (!defaults.searchEngines.some(engine => engine.slug === 'ddg')) throw Error('Missing search provider');
defaults.global = {searchEngineShortcutFallback: 'ddg', dateFormat: 'DD-MM-YYYY', timeFormat: '24-hour'};
defaults.glanceables = [{type: 'greeting'}, {type: 'date'}];
defaults.widgets = [[], [], []];
fs.writeFileSync(file, JSON.stringify(defaults, null, 2) + '\n');
