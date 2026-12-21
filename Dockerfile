FROM searxng/searxng:2026.12.12-24d2ed53d

COPY ./searxng.svg /usr/local/searxng/searx/static/themes/simple/img/searxng.svg
COPY ./searxng.png /usr/local/searxng/searx/static/themes/simple/img/searxng.png

COPY ./searxng.svg /usr/local/searxng/searx/static/themes/simple/img/favicon.svg
COPY ./searxng.png /usr/local/searxng/searx/static/themes/simple/img/favicon.png

COPY patches/brave-freshness.py /tmp/brave-freshness.py
RUN /usr/local/searxng/.venv/bin/python /tmp/brave-freshness.py /usr/local/searxng/searx/engines/braveapi.py
