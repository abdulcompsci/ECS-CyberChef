FROM --platform=$BUILDPLATFORM node:24-alpine AS build

WORKDIR /app

COPY app/package*.json ./
COPY src ./src

RUN npm ci --ignore-scripts

COPY app/ ./

# allocate 6gb to node so that it can build app without running out of memory and remove the zip file to save space
RUN npm run postinstall && \
    NODE_OPTIONS="--max-old-space-size=6144" npm run build && \
    rm -f /app/build/prod/CyberChef_*.zip



FROM nginx/nginx-unprivileged:stable-alpine

COPY --from=build /app/build/prod /usr/share/nginx/html/

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
