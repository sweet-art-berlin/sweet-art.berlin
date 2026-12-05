#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

dataset=''
required_artifacts='index.html'

[ -n "$dataset" ] || {
  echo "Set the Sweet Art production dataset in .scripts/release.sh" >&2
  exit 1
}

[ "$(zfs get -H -o value mounted "$dataset")" = 'yes' ] || {
  echo "Production dataset is not mounted: $dataset" >&2
  exit 1
}

destination=$(zfs get -H -o value mountpoint "$dataset")

case "$destination" in
/)
  echo "Refusing to release to the filesystem root" >&2
  exit 1
  ;;
/*) ;;
*)
  echo "Expected an absolute ZFS mountpoint: $destination" >&2
  exit 1
  ;;
esac

[ -d "$destination" ] && [ -w "$destination" ] || {
  echo "Production mountpoint is not writable: $destination" >&2
  exit 1
}

pnpm run build

locales=$(node -p 'require("./project.inlang/settings.json").locales.join(" ")')

[ -n "$locales" ] || {
  echo "No enabled locales found" >&2
  exit 1
}

for locale in $locales; do
  for artifact in $required_artifacts; do
    for extension in '' .br .gz; do
      file="build/$locale/$artifact$extension"

      [ -f "$file" ] || {
        echo "Build artifact missing: $file" >&2
        exit 1
      }
    done
  done

  echo "Build artifacts verified: $locale"
done

changes=$(mktemp -t release.XXXXXXXXXX)
trap 'rm -f "$changes"' EXIT

timestamp=$(date '+%Y%m%d%H%M.%S')

rsync -rclp \
  --delete \
  --chmod=D755,F644 \
  --out-format='%i %n' \
  build/ "$destination/" >"$changes"

while IFS= read -r entry; do
  case "$entry" in
  '>f'*) ;;
  *) continue ;;
  esac

  file=${entry#* }

  case "$file" in
  *.br | *.gz) continue ;;
  esac

  touch -m -t "$timestamp" "$destination/$file"

  for extension in .br .gz; do
    variant="$destination/$file$extension"

    if [ -f "$variant" ]; then
      touch -m -t "$timestamp" "$variant"
    fi
  done
done <"$changes"

while IFS= read -r entry; do
  case "$entry" in
  '>f'*) ;;
  *) continue ;;
  esac

  file=${entry#* }

  case "$file" in
  *.br) original=${file%.br} ;;
  *.gz) original=${file%.gz} ;;
  *) continue ;;
  esac

  if [ -f "$destination/$original" ]; then
    touch -m -r "$destination/$original" "$destination/$file"
  fi
done <"$changes"

/usr/local/sbin/zfs-deploy-send "$dataset"
