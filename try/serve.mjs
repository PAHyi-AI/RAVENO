// Chạy thử: phục vụ app web và API trên cùng một cổng.
// Chỉ nằm trên nhánh check/* của fork, không gửi PR.
// Dùng: node try/serve.mjs <thư mục bản web>
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { createApp } from '../backend/src/app.js';
import { config } from '../backend/src/config.js';

const require = createRequire(new URL('../backend/package.json', import.meta.url));
const express = require('express');

const web = path.resolve(process.argv[2]);
const mainJs = fs
  .readFileSync(path.join(web, 'main.dart.api.js'), 'utf8')
  .replaceAll('https://raveno-api.invalid/v1', `${config.publicBaseUrl}/v1`);

const app = express();
app.get('/main.dart.js', (req, res) => res.type('text/javascript').send(mainJs));
app.use(express.static(web));
app.use(createApp());
app.listen(config.port, () => console.log(`\nMở app tại: ${config.publicBaseUrl}\n`));
