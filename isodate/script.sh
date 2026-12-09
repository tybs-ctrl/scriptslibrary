#!/bin/bash

if [[ $# -ne 1 || ! -d "$1" ]]; then
  echo "A folder path was expected"
  exit 1
fi

folder=$1

while IFS= read -r -d '' path; do
  name=${path##*/}

  if [[ $name =~ (^|[^0-9])([0-9]{2})([-._])([0-9]{2})([-._])([0-9]{4})([^0-9]|$) ]]; then
    prefix=${BASH_REMATCH[1]}
    day=${BASH_REMATCH[2]}
    separator1=${BASH_REMATCH[3]}
    month=${BASH_REMATCH[4]}
    separator2=${BASH_REMATCH[5]}
    year=${BASH_REMATCH[6]}
    suffix=${BASH_REMATCH[7]}
    matched="${prefix}${day}${separator1}${month}${separator2}${year}${suffix}"

    iso=$(date -d "$year-$month-$day" +%Y-%m-%d 2>/dev/null) || continue

    new_name=${name/"$matched"/"${prefix}${iso}${suffix}"}
    [[ $new_name == "$name" ]] && continue

    new_path="${path%/*}/$new_name"

    if [[ -e $new_path || -L $new_path ]]; then
      if [[ $new_name == *.* && $new_name != .* ]]; then
        stem=${new_name%.*}
        extension=".${new_name##*.}"
      else
        stem=$new_name
        extension=""
      fi

      n=1
      while [[ -e "${path%/*}/${stem}_(${n})${extension}" || \
               -L "${path%/*}/${stem}_(${n})${extension}" ]]; do
        ((n += 1))
      done

      new_name="${stem}_(${n})${extension}"
      new_path="${path%/*}/$new_name"
    fi

    mv -- "$path" "$new_path"
    printf '%s -> %s\n' "$name" "$new_name"
  fi
done < <(find "$folder" -maxdepth 1 -type f -print0)
