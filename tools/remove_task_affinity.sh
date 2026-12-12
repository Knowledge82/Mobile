#!/usr/bin/env bash
# =============================================================================
# remove_task_affinity.sh — убирает android:taskAffinity="" из AndroidManifest.xml.
#
# Зачем: шаблон `flutter create` ставит MainActivity пустой taskAffinity. Из-за этого при
# входе через signInWithProvider (Google/GitHub в браузере) после выбора аккаунта браузер
# не возвращает пользователя в приложение, а результат входа теряется. Известные
# сообщения: firebase-android-sdk #6403, flutterfire #17831 (обход: убрать атрибут).
#
# Использование: tools/remove_task_affinity.sh <проект>/android/app/src/main/AndroidManifest.xml
# Можно запускать повторно: если атрибута уже нет, ничего не меняется.
# =============================================================================
set -euo pipefail
[ $# -eq 1 ] || { echo "Использование: $0 <AndroidManifest.xml>" >&2; exit 1; }
F="$1"
[ -f "$F" ] || { echo "Нет файла: $F" >&2; exit 1; }
if grep -q 'android:taskAffinity' "$F"; then
  [ -f "$F.bak" ] || cp "$F" "$F.bak"
  sed -i '/android:taskAffinity=""/d' "$F"
  echo "taskAffinity убран."
else
  echo "taskAffinity уже нет, ничего не меняю."
fi
