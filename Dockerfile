FROM node:22-alpine
WORKDIR /app 
COPY  --chown=node:node /app/package*.json ./
RUN  npm ci --legacy-peer-deps 
COPY /app . 
RUN mkdir /app/data && chown node:node /app/data
RUN npm run build
EXPOSE 3001
USER node
CMD [ "node", "server/server.js" ]