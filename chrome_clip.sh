#!/bin/bash
# 클립보드가 URL이면 기존 크롬 창에 새 탭으로 연다. 아니면 크롬만 앞으로 가져온다.
# http(s):// 없는 도메인(example.com, www.foo.co.kr/path)은 https://를 붙인다.
# AeroSpace alt-u에서 호출.
clip=$(pbpaste 2>/dev/null | head -c 4096)
# 앞뒤 공백·줄바꿈 제거
url=$(printf '%s' "$clip" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')

scheme_re='^https?://[^[:space:]]+$'
# 라벨.라벨...TLD(영문 2자 이상) [:포트] [/경로·?쿼리·#해시]
domain_re='^([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}(:[0-9]+)?([/?#][^[:space:]]*)?$'

if [[ "$url" =~ $scheme_re ]]; then
  exec open -a "Google Chrome" "$url"
elif [[ "$url" =~ $domain_re ]]; then
  exec open -a "Google Chrome" "https://$url"
else
  exec open -a "Google Chrome"
fi
