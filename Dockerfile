# Stage 1: Build the Elm application (x86_64 — Elm has no ARM binary)
FROM --platform=linux/amd64 node:20-alpine AS builder

RUN npm install -g elm@latest-0.19.1 --unsafe-perm=true

WORKDIR /app

COPY elm.json ./
COPY src/ ./src/

RUN elm make src/Main.elm --optimize --output=elm.js

COPY index.html ./

# Stage 2: Serve with nginx
FROM nginx:alpine

COPY --from=builder /app/index.html /usr/share/nginx/html/
COPY --from=builder /app/elm.js /usr/share/nginx/html/

COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
