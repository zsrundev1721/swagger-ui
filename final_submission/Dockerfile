FROM public.ecr.aws/docker/library/node:24-bookworm-slim

WORKDIR /workspace

RUN set -eux; \
    if [ -f /etc/apt/sources.list.d/debian.sources ]; then \
sed -i 's#deb.debian.org#mirrors.tuna.tsinghua.edu.cn#g; s#security.debian.org#mirrors.tuna.tsinghua.edu.cn#g' /etc/apt/sources.list.d/debian.sources; \
    elif [ -f /etc/apt/sources.list ]; then \
sed -i 's#deb.debian.org#mirrors.tuna.tsinghua.edu.cn#g; s#security.debian.org#mirrors.tuna.tsinghua.edu.cn#g' /etc/apt/sources.list; \
    fi; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates unzip curl wget; \
    rm -rf /var/lib/apt/lists/*

COPY . /workspace/context

RUN set -eux; \
    mkdir -p /workspace/app; \
    if [ -f /workspace/context/repo.zip ]; then \
unzip -q /workspace/context/repo.zip -d /workspace/unpacked; \
test -d /workspace/unpacked/repo; \
cp -a /workspace/unpacked/repo/. /workspace/app/; \
    elif [ -d /workspace/context/repo ]; then \
cp -a /workspace/context/repo/. /workspace/app/; \
    else \
cp -a /workspace/context/. /workspace/app/; \
    fi; \
    test -f /workspace/app/Dockerfile

WORKDIR /workspace/app

RUN set -eux; test -f package.json; node -e "const fs=require('fs'); const pkg=JSON.parse(fs.readFileSync('package.json','utf8')); console.log('node package metadata ok: '+(pkg.name||'unnamed'))"

CMD ["node", "-e", "console.log('assignment image ready')"]
