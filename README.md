# uconv

[![Docker Build](https://img.shields.io/github/actions/workflow/status/genzouw/uconv/docker-build.yml?branch=main&label=docker%20build&style=for-the-badge)](https://github.com/genzouw/uconv/actions/workflows/docker-build.yml)

## Description

This is a Docker wrapper for the "uconv" command.
This can be used without installing the "uconv" command locally, which is very convenient.

- [uconv(1) - Linux man page](https://linux.die.net/man/1/uconv)

**※"uconv"コマンドを使えば、アルファベット、ひらがな、カタカナを容易に変換できます。**

_Please contact me anytime if you have a problem or request! My information is posted at the bottom of this document._

## Requirements

- [Docker](https://www.docker.com/)

## Installation

No installation is required.

The image is published to the GitHub Container Registry as `ghcr.io/genzouw/uconv`, for `linux/amd64` and `linux/arm64`.
The Docker Hub image `genzouw/uconv` is no longer updated.
Use `ghcr.io/genzouw/uconv` instead.

## Usage

```bash
$ echo aiueo | docker run -i --rm ghcr.io/genzouw/uconv -x hiragana
あいうえお

$ echo aiueo | docker run -i --rm ghcr.io/genzouw/uconv -x katakana
アイウエオ

$ echo あいうえお | docker run -i --rm ghcr.io/genzouw/uconv -x latin
aiueo

$ echo あいうえお | docker run -i --rm ghcr.io/genzouw/uconv -x katakana
アイウエオ
```

## Author Information

[genzouw](https://genzouw.com)

- Twitter : @genzouw ( <https://twitter.com/genzouw> )
- Facebook : genzouw ( <https://www.facebook.com/genzouw> )
- LinkedIn : genzouw ( <https://www.linkedin.com/in/genzouw/> )
- Gmail : <genzouw@gmail.com>
