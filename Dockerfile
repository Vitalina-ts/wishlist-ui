# Stage 1: Build frontend
FROM node:22.16.0-alpine3.22 AS build

WORKDIR /app

# Install dependencies separately for better caching
COPY package*.json ./

RUN npm ci

# API address passed during image build
ARG VITE_API_BASE
ENV VITE_API_BASE=${VITE_API_BASE}

# Copy source code and build frontend
COPY . .

RUN npm run build


# Stage 2: Serve frontend with Nginx
FROM nginx:1.28.0-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
