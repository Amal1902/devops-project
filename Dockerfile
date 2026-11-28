FROM nginx:alpine

COPY safezone/ /usr/share/nginx/html

EXPOSE 80
