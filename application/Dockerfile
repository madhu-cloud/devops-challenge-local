# Build minimal Node image
FROM node:20-alpine

WORKDIR /app
COPY package.json package-lock.json* /app/
RUN npm install --production || npm install --production --legacy-peer-deps

COPY src/ /app/src/
ENV PORT=8080
EXPOSE 8080

USER 1000
CMD ["npm", "start"]
