FROM alpine:3.25

LABEL maintainer "genzouw <genzouw@gmail.com>"

# icu だけでは英語向けの縮小データ (icu-data-en) が入り、-x hiragana などの変換規則が無い。
# 変換規則を含む icu-data-full を明示して入れる。
RUN apk add --no-cache icu icu-data-full \
 && adduser -D -H -u 1000 uconv

USER 1000

ENTRYPOINT ["uconv"]
