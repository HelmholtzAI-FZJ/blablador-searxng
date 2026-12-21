FROM searxng/searxng:2026.12.12-24d2ed53d

COPY ./searxng.svg /usr/local/searxng/searx/static/themes/simple/img/searxng.svg
COPY ./searxng.png /usr/local/searxng/searx/static/themes/simple/img/searxng.png

COPY ./searxng.svg /usr/local/searxng/searx/static/themes/simple/img/favicon.svg
COPY ./searxng.png /usr/local/searxng/searx/static/themes/simple/img/favicon.png
