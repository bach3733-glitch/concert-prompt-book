#!/usr/bin/env bash
# 현재 커밋의 GitHub Pages 배포가 끝나는 즉시 공개 페이지를 확인한다.
# 이미 끝난 배포라면 기다리지 않는다.
# 사용법: scripts/check-live.sh [최대 대기 초, 기본 100]
# 종료 코드: 0 정상, 1 배포 실패 또는 내용 불일치, 2 시간 초과
set -uo pipefail
cd "$(dirname "$0")/.."

limit=${1:-100}
interval=${CHECK_INTERVAL:-2}
sha=$(git rev-parse HEAD)
repo=$(git remote get-url origin | sed -E 's#\.git/?$##; s#/$##; s#^.*[/:]([^/:]+/[^/]+)$#\1#')
if [ -s CNAME ]; then
  url="https://$(tr -d '[:space:]' < CNAME)/"
else
  url="https://${repo%%/*}.github.io/${repo#*/}/"
fi

SECONDS=0
while :; do
  state=$(gh api "repos/$repo/actions/runs?head_sha=$sha&per_page=20" \
    --jq '[.workflow_runs[]|select(.name=="pages build and deployment")][0]|"\(.status) \(.conclusion)"' 2>/dev/null) || state="조회 실패"
  case "$state" in
    "completed success") break ;;
    completed*) echo "배포 실패: ${sha:0:7} ($state)"; exit 1 ;;
  esac
  if [ "$SECONDS" -ge "$limit" ]; then
    echo "시간 초과: ${sha:0:7} 배포를 ${limit}초 안에 확인하지 못함 (마지막 상태: $state)"
    exit 2
  fi
  sleep "$interval"
done
echo "배포 완료: ${sha:0:7} (대기 ${SECONDS}초)"

# 배포 직후에는 이전 내용이 잠시 보일 수 있어 짧게 다시 확인한다.
for _ in 1 2 3 4 5; do
  if curl -fsSL -m 10 "$url?v=${sha:0:7}" 2>/dev/null | cmp -s - <(git show HEAD:index.html); then
    echo "내용 일치: $url"
    exit 0
  fi
  sleep "$interval"
done
echo "내용 불일치 또는 접속 실패: $url"
exit 1
