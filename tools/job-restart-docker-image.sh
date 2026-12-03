if [[ $# -ne 1 || -z "$1" ]]; then
  echo "Usage: $0 <project>" >&2
  exit 1
fi

ORG="onecx"
PROJECT="$1"
REPO="$ORG/$PROJECT"

gh pr list \
  --repo "$REPO" \
  --state open \
  --label docker-image \
  --limit 1000 \
  --json number,headRefOid,title \
  --jq '.[] | [.number, .headRefOid, .title] | @tsv' |
while IFS=$'\t' read -r PR SHA TITLE; do
  echo "Processing PR #$PR: $TITLE ($SHA)"

  gh run list \
    --repo "$REPO" \
    --commit "$SHA" \
    --limit 1000 \
    --json databaseId \
    --jq '.[].databaseId' |
  while read -r RUN_ID; do
    echo "  Rerunning workflow $RUN_ID"
    gh run rerun "$RUN_ID" --repo "$REPO"
  done
done
