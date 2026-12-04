# --- Base / Dependencies Stage ---
FROM ruby:3.2-slim AS base

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /site

RUN gem install bundler:4.0.20 --no-document

COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4 --retry 3

COPY . .

# --- Development Stage (live-reloading Jekyll server) ---
# Usage: docker build --target dev -t gittuf-site:dev .
#        docker run --rm -p 4000:4000 -p 35729:35729 -v "$(pwd):/site" gittuf-site:dev
FROM base AS dev

EXPOSE 4000 35729

CMD ["bundle", "exec", "jekyll", "serve", "--host", "0.0.0.0", "--port", "4000", "--livereload"]

# --- Build Stage ---
FROM base AS build

ENV JEKYLL_ENV=production
RUN bundle exec jekyll build

# --- Production Stage (lightweight static server) ---
# Usage: docker build -t gittuf-site .
#        docker run --rm -p 8080:80 gittuf-site
FROM nginx:1.27-alpine AS production

COPY --from=build /site/_site /usr/share/nginx/html

# Support Jekyll's extensionless permalinks (e.g. /documentation/maintainers/tui -> tui.html)
RUN printf 'server {\n\
    listen 80;\n\
    server_name _;\n\
    root /usr/share/nginx/html;\n\
    index index.html;\n\
\n\
    gzip on;\n\
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml text/javascript image/svg+xml;\n\
\n\
    error_page 404 /404.html;\n\
\n\
    location / {\n\
        try_files $uri $uri/ $uri.html =404;\n\
    }\n\
}\n' > /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
