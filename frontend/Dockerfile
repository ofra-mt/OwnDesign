FROM nginx:alpine
COPY *.html /usr/share/nginx/html/
COPY css /usr/share/nginx/html/css
COPY img /usr/share/nginx/html/img
COPY js /usr/share/nginx/html/js
COPY vendor /usr/share/nginx/html/vendor
COPY docker/default.conf.template /etc/nginx/templates/
COPY docker/config.js.template /etc/nginx/config.js.template
COPY docker/40-config.sh /docker-entrypoint.d/40-config.sh
RUN chmod +x /docker-entrypoint.d/40-config.sh
ENV PORT=8080
