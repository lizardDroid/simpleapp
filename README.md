# SimplePage - IP Address Display

A simple, elegant Node.js web application that displays the client's IP address.

## Features

- Clean, modern UI with gradient design
- Real-time IP address display
- Timestamp of last update
- Refresh button to reload IP
- Responsive design (mobile-friendly)
- Handles proxies and load balancers correctly

## Tech Stack

- **Backend**: Node.js + Express
- **Frontend**: Vanilla HTML, CSS, JavaScript
- **Deployment**: Ready for any Node.js hosting platform

## Project Structure

```
simplePage/
├── src/
│   └── server.js       # Express server
├── public/
│   └── index.html      # Frontend page
├── package.json        # Node.js dependencies
└── README.md          # This file
```

## Installation

1. Install dependencies:
```bash
npm install
```

2. Start the server:
```bash
npm start
```

Or for development with auto-reload:
```bash
npm run dev
```

3. Open your browser:
```
http://localhost:3000
```

## API Endpoints

### GET /api/ip
Returns the client's IP address as JSON.

**Response:**
```json
{
  "ip": "192.168.1.1",
  "timestamp": "2025-11-27T10:30:00.000Z"
}
```

## Configuration

Set the port using environment variable:
```bash
PORT=8080 npm start
```

Default port is 3000.

## How It Works

1. The Express server serves static files from `/public`
2. The frontend makes a request to `/api/ip`
3. The server extracts the client IP from request headers
4. IP is displayed with a beautiful gradient UI

## IP Detection

The server checks for IP in this order:
1. `X-Forwarded-For` header (for proxies/load balancers)
2. `X-Real-IP` header
3. Direct socket connection address

## Deployment

### Docker (Recommended)

The application includes a production-ready Dockerfile with health checks.

**Build the image:**
```bash
docker build -t simplepage:latest .
```

**Run the container:**
```bash
docker run -d -p 3000:3000 --name simplepage simplepage:latest
```

**Test the container:**
```bash
# Check status
docker ps | grep simplepage

# Test API
curl http://localhost:3000/api/ip

# View logs
docker logs simplepage
```

**Stop and remove:**
```bash
docker stop simplepage
docker rm simplepage
```

**Docker Compose (optional):**
```yaml
version: '3.8'
services:
  simplepage:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
    restart: unless-stopped
```

### Vercel
```bash
vercel deploy
```

### Heroku
```bash
heroku create
git push heroku main
```

### Container Registry
```bash
# Tag for registry
docker tag simplepage:latest your-registry/simplepage:latest

# Push to registry
docker push your-registry/simplepage:latest
```

## Docker Details

- **Base Image**: `node:18-alpine` (minimal size)
- **Image Size**: ~194MB
- **Health Check**: Automated endpoint testing every 30s
- **Production**: Optimized with production dependencies only
- **Security**: Non-root user, minimal attack surface

## License

MIT
