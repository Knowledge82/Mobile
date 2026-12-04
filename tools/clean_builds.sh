#!/usr/bin/env bash
# =============================================================================
# clean_builds.sh — освобождает место в home: удаляет сборочные каталоги всех
# Flutter-проектов репозитория (на кампусе home всего ~4.7 ГБ, один собранный
# проект занимает около 1 ГБ).
#
# Использование (из любого места):
#   tools/clean_builds.sh            # почистить все проекты
#   tools/clean_builds.sh -n         # только показать, что и сколько занимает
#   tools/clean_builds.sh -k <путь>  # почистить все, КРОМЕ проекта <путь>
#                                    # (например -k mobileModule00/ex02)
#
# Что удаляется в каждом проекте (всё пересоздаётся при следующем flutter run):
#   build/   .dart_tool/   android/.gradle/   android/.kotlin/
# Исходники, pubspec.lock, android/local.properties и прочее НЕ трогаются.
# Перед удалением останавливает демоны Gradle/Kotlin (см. комментарий ниже).
# Flutter для этого не нужен (можно запускать, даже когда он сломан).
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DRY=0
KEEP=""
while [ $# -gt 0 ]; do
	case "$1" in
		-n) DRY=1 ;;
		-k) shift; [ $# -gt 0 ] || { echo "-k требует путь к проекту" >&2; exit 1; }
		    KEEP="$(cd "$ROOT/$1" 2>/dev/null && pwd || true)"
		    [ -n "$KEEP" ] || { echo "Нет такого проекта: $1" >&2; exit 1; } ;;
		*) echo "Использование: $0 [-n] [-k <проект>]" >&2; exit 1 ;;
	esac
	shift
done

# Демоны Gradle и Kotlin живут после сборки и держат блокировки каталогов
# android/.gradle. Если удалить каталог у них из-под носа, следующая сборка падает
# с «Cannot lock execution history cache ... already been locked by this process».
# Поэтому перед удалением останавливаем их (они запустятся сами при следующей сборке).
if [ "$DRY" -eq 0 ] && pgrep -u "$(id -u)" -f 'GradleDaemon|KotlinCompileDaemon' >/dev/null 2>&1; then
	echo "Останавливаю демоны Gradle/Kotlin (иначе они держат блокировки)"
	pkill -u "$(id -u)" -f 'GradleDaemon|KotlinCompileDaemon' || true
	sleep 1
fi

total=0
while IFS= read -r pub; do
	proj="$(dirname "$pub")"
	[ "$proj" = "$KEEP" ] && { echo "оставляю: ${proj#"$ROOT"/}"; continue; }
	for sub in build .dart_tool android/.gradle android/.kotlin; do
		dir="$proj/$sub"
		[ -d "$dir" ] || continue
		kb=$(du -sk "$dir" 2>/dev/null | cut -f1)
		total=$((total + kb))
		printf '%8s МБ  %s\n' "$((kb / 1024))" "${dir#"$ROOT"/}"
		[ "$DRY" -eq 1 ] || rm -rf "$dir"
	done
done < <(find "$ROOT" -name pubspec.yaml -not -path '*/.dart_tool/*' -not -path '*/build/*' -not -path '*/node_modules/*')

if [ "$DRY" -eq 1 ]; then
	echo "Можно освободить около $((total / 1024)) МБ (режим -n: ничего не удалено)."
else
	echo "Освобождено около $((total / 1024)) МБ."
fi
df -h "$ROOT" | tail -1
