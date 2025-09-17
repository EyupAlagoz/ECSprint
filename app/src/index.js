const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

app.get('/health', (req,res)=> res.json({status:'ok', time: new Date().toISOString()}));
app.get('/', (req,res)=> res.send('Hello from ECSprint CI/CD EC2 pipeline demo'));

app.listen(port, ()=> console.log(`App listening on port ${port}`));
