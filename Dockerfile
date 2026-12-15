FROM node:22-alpine
WORKDIR /app
COPY justtwo.tar.gz /tmp/justtwo.tar.gz
RUN tar -xzf /tmp/justtwo.tar.gz --strip-components=1 -C /app \
    && npm install --omit=dev \
    && rm -f /tmp/justtwo.tar.gz \
    && chown -R node:node /app
ENV NODE_ENV=production
USER node
EXPOSE 3000
CMD ["node", "server/index.js"]
