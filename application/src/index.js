const express = require('express');
const app = express();
const port = process.env.PORT || 8080;

app.get('/', (req, res) => {
  res.send(`Hello from myapp! ENV=${process.env.NODE_ENV || 'dev'} VERSION=${process.env.IMAGE_TAG || 'local'}`);
});

app.get('/healthz', (req, res) => res.status(200).send('ok'));
app.get('/readyz', (req, res) => res.status(200).send('ready'));

app.listen(port, () => console.log(`myapp listening on port ${port}`));
