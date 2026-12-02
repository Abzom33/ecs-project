FROM node:22
WORKDIR /app
COPY /app/package*.json ./
RUN  npm ci --legacy-peer-deps 
COPY /app .
RUN npm run build
EXPOSE 3001
CMD [ "node", "server/server.js" ]