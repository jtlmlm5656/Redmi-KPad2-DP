#!/system/bin/sh
mapper_reload_enabled(){
 [ "$(cat ../mapper.mode 2>/dev/null)" = reload ]
}
mapper_load(){
 mapper_reload_enabled || return 1
 configured=$(sed -n '1p' ../shushuys.path 2>/dev/null | tr -d '\r')
 configured=$(printf '%s' "$configured" | sed 's/^﻿//')
 case "$configured" in /*) ;; *) echo 'Invalid shushuys.path: expected an absolute file path' >&2; return 1;; esac
 [ -f "$configured" ] && [ -x "$configured" ] || { echo 'Configured mapper executable is missing or not executable' >&2; return 1; }
 mapper_executable=$(readlink -f "$configured") || return 1
 sha256sum "$mapper_executable" | grep -q '^e33e1436164f31a9a5d0167bea6c9b79b3c092458606284a9e0d8fb39d992270 ' || { echo 'Unsupported mapper executable version' >&2; return 1; }
 mapper_directory=${mapper_executable%/*}
 [ -n "$mapper_directory" ] || mapper_directory=/
}
