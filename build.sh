#!/bin/bash
set -euo pipefail

PKG=syspulse
# Извлекаем версию из main.go
VER=$(grep -oP 'const Version = "\K[0-9.]+' main.go)
echo "Building package ${PKG} version ${VER}"

# Сборка статического бинарника
GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -o dist/syspulse .

# Подготовка структуры пакета
ROOT=build/${PKG}_${VER}
mkdir -p "${ROOT}/DEBIAN" "${ROOT}/usr/bin"
cp dist/syspulse "${ROOT}/usr/bin/${PKG}"
chmod 755 "${ROOT}/usr/bin/${PKG}"

# Создание control файла
cat > "${ROOT}/DEBIAN/control" <<EOF
Package: ${PKG}
Version: ${VER}
Section: utils
Priority: optional
Architecture: amd64
Maintainer: DevOps Team <devops@example.com>
Description: Lightweight CLI tool for a system health snapshot
 Reads /proc and reports uptime, load average and memory info.
Depends: libc6 (>= 2.17)
EOF

# Сборка .deb пакета
mkdir -p dist
dpkg-deb --build --root-owner-group "${ROOT}" "dist/${PKG}_${VER}_amd64.deb"

echo "Build complete: dist/${PKG}_${VER}_amd64.deb"
