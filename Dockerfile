# ============================================================
# hongguo-web 拾光坞 N3 (RK3566 / ARM64) 专用镜像
# 由 GitHub Actions 云端构建，产物为 hongguo-web-n3.tar
#
# 关键点：构建阶段不执行任何 arm64 二进制，
# 因此在 x86 runner 上使用 buildx --platform linux/arm64 构建时
# 不需要额外安装 QEMU 模拟器（工作流里仍保留 QEMU 以兼容未来版本）。
# ============================================================

ARG BASE_IMAGE=node:24-bookworm-slim
FROM ${BASE_IMAGE}

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Shanghai \
    PORT=8000 \
    BIND_HOST=0.0.0.0 \
    HG_OPEN_BROWSER=0 \
    NODE_ENV=production

WORKDIR /app

# 保留一份默认配置模板。
# 当 N3 上把宿主机的一个空目录挂到 /app/server/config 时，
# 容器启动会自动补回 config.json，避免"挂载后配置丢失"。
COPY server/config/config.json /app/.config-template/config.json

COPY . /app

EXPOSE 8000

CMD ["sh", "-c", "mkdir -p /app/download /app/server/stream-cache && if [ ! -f /app/server/config/config.json ]; then cp /app/.config-template/config.json /app/server/config/config.json; fi && exec node /app/server/src/main.js"]
