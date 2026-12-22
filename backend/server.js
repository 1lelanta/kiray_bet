import { createApp } from './src/app.js';

const port = Number(process.env.PORT ?? 8080);

createApp().listen(port, '0.0.0.0', () => {
  console.log(`Kiray Bet area statistics listening on port ${port}`);
});
