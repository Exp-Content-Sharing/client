# Stage 1: Build Stage
FROM debian:bookworm-slim AS build-env

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

# Clone Flutter SDK
RUN git clone https://github.com/flutter/flutter.git /usr/local/flutter \
    && cd /usr/local/flutter \
    && git checkout 3.41.9

# Set Flutter path
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Pre-download Flutter artifacts
RUN flutter doctor

# Copy project files
WORKDIR /app
COPY . .

# Build the web app
RUN flutter build web --release

# Stage 2: Serve Stage
FROM nginx:alpine

# Copy built assets from build-env
COPY --from=build-env /app/build/web /usr/share/nginx/html

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 80
EXPOSE 80

# Copy the configuration script to execute before nginx starts
COPY replace_config.sh /docker-entrypoint.d/40-replace-config.sh
RUN chmod +x /docker-entrypoint.d/40-replace-config.sh

CMD ["nginx", "-g", "daemon off;"]
