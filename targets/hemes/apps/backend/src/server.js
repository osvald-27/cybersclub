import http from 'http';
import express from 'express';
import cors from 'cors';
import { router } from './interfaces/http/routes.js';
import { attachWebSocketServer } from './interfaces/streams/ws-gateway.js';

const PORT = Number(process.env.PORT || 8000);
const app = express();

app.use(cors());
app.use(express.json());
app.use('/api', router);

const server = http.createServer(app);
attachWebSocketServer(server);

server.listen(PORT, '0.0.0.0', () => {
  console.log(`[hemes-backend] Listening on http://0.0.0:${PORT}`);
});
