# Ghost bot — voice needs ffmpeg to decode Discord audio and play speech.
FROM node:20-slim

# ffmpeg decodes/encodes voice audio; ca-certificates for HTTPS calls.
RUN apt-get update \
  && apt-get install -y --no-install-recommends ffmpeg ca-certificates \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package*.json ./
RUN npm install --omit=dev
COPY . .

# Render sets $PORT; the bot listens on it for the health check.
CMD ["node", "index.js"]
