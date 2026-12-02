# Ghost bot — voice needs ffmpeg to decode Discord audio and play speech.
FROM node:20-slim

# ffmpeg decodes/encodes voice audio; ca-certificates for HTTPS calls.
# python3/make/g++ build the native @discordjs/opus module (no prebuilt binary).
RUN apt-get update \
  && apt-get install -y --no-install-recommends ffmpeg ca-certificates python3 make g++ \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package*.json ./
RUN npm install --omit=dev
COPY . .

# Render sets $PORT; the bot listens on it for the health check.
CMD ["node", "index.js"]
